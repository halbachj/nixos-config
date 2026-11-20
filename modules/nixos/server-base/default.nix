{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      timeout = 5;
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = true;
    };
    initrd.systemd.enable = true;
    # Load common physical and virtual-server storage drivers before resolving
    # the root partition created by Disko.
    initrd.kernelModules = [
      "ahci"
      "nvme"
      "sd_mod"
      "virtio_pci"
      "virtio_blk"
      "virtio_scsi"
    ];
    supportedFilesystems = {
      ext4 = true;
      btrfs = true;
      vfat = true;
      ntfs = true;
    };
  };

  networking = {
    useDHCP = lib.mkDefault true;
    useNetworkd = true;
    firewall.enable = true;
  };

  services.resolved.enable = true;

  systemd.network.wait-online.enable = false;

  nix = {
    enable = true;
    package = pkgs.nix;
    channel.enable = false;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 5d";
    };
    optimise.automatic = true;
    settings = {
      auto-allocate-uids = true;
      use-cgroups = true;
      sandbox = true;
      use-xdg-base-directories = true;
      substituters = [
        "https://cache.nixos.org/"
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
      flake-registry = "";
    };
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
    startWhenNeeded = true;
  };

  services.tailscale.enable = true;

  systemd.services.tailscale-autologin = {
    description = "Enroll this server in Tailscale using the installation auth key";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [
      "network-online.target"
      "tailscaled.service"
    ];
    unitConfig.ConditionPathExists = "/var/lib/tailscale/auth-key";
    serviceConfig.Type = "oneshot";
    script = ''
      auth_key="$(< /var/lib/tailscale/auth-key)"
      for _ in $(seq 1 30); do
        if ${pkgs.tailscale}/bin/tailscale up --auth-key="$auth_key"; then
          rm -f /var/lib/tailscale/auth-key
          exit 0
        fi
        sleep 2
      done
      exit 1
    '';
  };

  security = {
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = true;
    };
    sudo.enable = false;
  };

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_CTYPE = "en_US.UTF8";
      LC_ADDRESS = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MESSAGES = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
      LC_COLLATE = "en_US.UTF-8";
    };
  };

  console.keyMap = "de-latin1";

  services.userborn.enable = true;
  users.mutableUsers = false;

  programs.nix-ld.enable = true;

  sops = {
    age.keyFile = "/var/lib/sops-nix/key.txt";
    age.generateKey = true;
    secrets = { };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  system.stateVersion = lib.mkDefault "25.05";
}
