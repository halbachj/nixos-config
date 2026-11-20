{
  inputs,
  flake,
  hostName,
  pkgs,
  lib,
  ...
}:
let
  tailscaleAuthKeyFile = builtins.getEnv "TAILSCALE_AUTH_KEY_FILE";
in
{
  imports = [
    "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  services.openssh.enable = true;

  users.users.root.openssh.authorizedKeys.keys = [
    # Add SSH public keys for headless installation:
    # "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA..."
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsZLGKAJdFvd76p74eJpZQwvSXTGpdIwhnYSfHbi+cU"
  ];

  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "nixos";
    initialHashedPassword = lib.mkForce null;
  };

  # The recipient only needs to boot the USB; the guided server installer opens
  # automatically on the physical console and remains available after it exits.
  services.getty.autologinUser = "nixos";
  programs.bash.interactiveShellInit = ''
    if [ "$(tty)" = /dev/tty1 ] && [ -z "''${NIXOS_SERVER_INSTALLER_STARTED:-}" ]; then
      export NIXOS_SERVER_INSTALLER_STARTED=1
      sudo nixos-installer --profile server
    fi
  '';

  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = with pkgs; [
    git
    curl
    jq
    gum
    networkmanager
    vim
    python3
    inputs.disko.packages.x86_64-linux.default
    nixos-anywhere
    (pkgs.writeShellScriptBin "nixos-installer" (builtins.readFile ./installer.sh))
  ];

  isoImage.contents = [
    {
      source = lib.cleanSourceWith {
        src = ./../..;
        filter =
          path: type:
          let
            name = baseNameOf path;
          in
          name != ".git"
          && name != ".direnv"
          && name != ".envrc"
          && name != "keys.txt"
          && name != "secrets.yaml"
          && !(lib.hasPrefix "result" name);
      };
      target = "/nixos-config";
    }
  ]
  ++ lib.optionals (tailscaleAuthKeyFile != "") [
    {
      source = /. + tailscaleAuthKeyFile;
      target = "/tailscale-auth-key";
    }
  ];

  system.stateVersion = "25.05";
}
