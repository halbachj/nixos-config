# SPDX-FileCopyrightText: 2024 2024
# SPDX-FileContributor: Darragh Elliott
#
# SPDX-License-Identifier: MIT

# Curtesy from Darragh, who showed me NixOS
# https://codeberg.org/delliott/nixos-config

{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  # Enable flakes and better nix commands
  nix = {
    enable = true;
    package = pkgs.lix.overrideAttrs (old: {
      # Lix 2.95.4 removed this option; nixpkgs still passes it.
      mesonFlags = builtins.filter (flag: !(lib.hasPrefix "-Dmimalloc=" flag)) old.mesonFlags;
    });
    # Disable channels
    channel.enable = false;
    # Automatically collect garbage delete old generations/profiles
    # As bootloaders are set to keep 10 entries, garbage collection does not remove those last 10 entries.
    # So can still rollback safely
    gc = {
      automatic = true;
      dates = "weekly";
      # Keep only the last 10 generations
      # see https://nix.dev/manual/nix/2.25/command-ref/nix-collect-garbage
      # and https://nix.dev/manual/nix/2.25/command-ref/nix-env/delete-generations#generations-count
      # See https://github.com/NixOS/nix/pull/10426 for why I cant set a number of generations to keep
      options = "--delete-older-than 5d";
    };
    # Optimise the store every day
    optimise = {
      automatic = true;
      dates = [ "daily" ];
    };
    settings = {
      # Lock down access to nix
      allowed-users = [ ];
      trusted-users = [ "@wheel" ];
      # Take advantage of some shiny linux specific features
      auto-allocate-uids = true;
      use-cgroups = true;
      sandbox = true;
      # Put config and etc in sensible places
      use-xdg-base-directories = true;
      # More substitors to avoid building the world
      substituters = [
        # Normal
        "https://cache.nixos.org/"
        # Self explanatory
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      experimental-features = [
        "nix-command"
        "flakes"
        "auto-allocate-uids"
        "cgroups"
      ];
      # Disable global registry and hence ensure maximum usage of local flake definitions and reduce system contact with internet
      flake-registry = "";
    };
  };
  # Prune stale auto GC roots.
  #
  # Every `nix build`, `nix-shell` and `nix develop` registers a symlink in
  # /nix/var/nix/gcroots/auto/ to keep its result alive. The garbage collector
  # never removes these roots, only old generations, so every one-off build,
  # devshell and `nix-shell` env pins its full closure forever. Left alone this
  # hoarded ~200 GiB here: old system closures, stale home-manager generations
  # and long-dead devshells (srsran, ardupilot-sitl, ...).
  #
  # This unit deletes auto roots whose symlinks have not been touched for
  # `grace` days. It runs immediately before nix-gc.service so the same weekly
  # pass also frees the space held by whatever got unpinned. Nothing of value
  # is lost: devshells are recreated on the next `nix develop`, and stale
  # `result` symlinks in project directories only mean a rebuild.
  systemd.services.nix-gcroots-prune =
    let
      grace = 14; # days an unused root may survive
    in
    {
      description = "Delete stale nix GC roots (dead nix build/develop registrations)";
      # Run right before the weekly garbage collection...
      before = [ "nix-gc.service" ];
      # ...and whenever that unit is started.
      wantedBy = [ "nix-gc.service" ];
      serviceConfig.Type = "oneshot";
      script = ''
        ${pkgs.findutils}/bin/find /nix/var/nix/gcroots/auto -type l -mtime +${toString grace} -delete
      '';
    };

  # Emulate other versions of linux I expect to deploy configs on.
  # All systems supported by the flake, except for the current platform and all darwin platforms
  boot.binfmt.emulatedSystems = builtins.filter (
    item: item != pkgs.stdenv.hostPlatform.system && (lib.strings.hasSuffix "linux" item)
  ) (import inputs.systems);

  # Use the new shiny rebuild and switch scripts
  system = {
    switch = {
      enable = true;
    };
    #rebuild = {
    #  enableNg = true;
    #};
  };
}
