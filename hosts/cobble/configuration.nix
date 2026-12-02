{
  lib,
  inputs,
  flake,
  pkgs,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.disko
    { _module.args.diskA = "/dev/disk/by-id/ata-WDC_WD10EURX-63UY4Y0_WD-WCC4J6SAH235"; }
    { _module.args.diskB = "/dev/disk/by-id/ata-WDC_WD10EURX-83UY4Y0_WD-WCC4J4TJULZU"; }
    ./disks.nix
    ./hardware-configuration.nix

    flake.nixosModules.server-base
    flake.nixosModules.users-twostone
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  networking = {
    hostName = "cobble";
    useDHCP = lib.mkForce false;
    nameservers = [
      "10.10.10.2"
      "134.226.32.57"
    ];
  };

  # The machine is on a static-only network; there is no DHCP server.
  systemd.network.networks."10-uplink" = {
    matchConfig.Name = "enp3s0";
    address = [ "10.10.10.86/24" ];
    routes = [
      {
        Gateway = "10.10.10.194";
        GatewayOnLink = true;
      }
    ];
    networkConfig = {
      DHCP = "no";
      IPv6AcceptRA = false;
      DNS = [
        "10.10.10.2"
        "134.226.32.57"
      ];
    };
    linkConfig.RequiredForOnline = "routable";
  };

  services.resolved.settings.Resolve = {
    DNS = [
      "10.10.10.2"
      "134.226.32.57"
    ];
    FallbackDNS = lib.mkForce [ ];
  };

  # NTP is unavailable on this network. Keep the RTC in UTC and do not run a
  # time daemon; the clock is set from the current correct time at install.
  time = {
    timeZone = "Europe/Dublin";
    hardwareClockInLocalTime = false;
  };
  services.timesyncd.enable = false;
  services.automatic-timezoned.enable = false;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  services.openssh.settings = {
    PasswordAuthentication = lib.mkForce true;
    KbdInteractiveAuthentication = lib.mkForce false;
    PermitRootLogin = lib.mkForce "prohibit-password";
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsZLGKAJdFvd76p74eJpZQwvSXTGpdIwhnYSfHbi+cU"
  ];

  users.users.twostone = {
    hashedPassword = "$6$DqN315h1AOJg2Vyj$EXTcdKUXareoNUBTD5DyE2Igohc/OQwkrzqxYJtYvCgTgmAWLHiFvVE4paT7neAwmJyBAOiuTUBMZw5fUz4C4.";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsZLGKAJdFvd76p74eJpZQwvSXTGpdIwhnYSfHbi+cU"
    ];
  };

  # Minimal server tooling; no desktop environment.
  environment.systemPackages = with pkgs; [
    btop
    curl
    git
    htop
    rsync
    tmux
    vim
    wget
  ];

  hardware.enableRedistributableFirmware = true;

  # AMD Radeon (Oland, GCN 1.0; PCI 1002:6611). The in-kernel amdgpu driver
  # already binds this card, including its UVD firmware; what was missing is
  # the userspace stack. Mesa supplies radeonsi (OpenGL/EGL), RADV (Vulkan)
  # and rusticl (OpenCL) via /run/opengl-driver. ROCm/HIP is not an option on
  # GCN 1.0 - kfd rejects this chip ("OLAND not supported in kfd").
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      mesa.opencl
      ocl-icd
    ];
  };

  # rusticl only advertises its devices to processes that opt in.
  environment.sessionVariables.RUSTICL_ENABLE = "radeonsi";

  # UAS pipeline web service (started with ./server/run)
  networking.firewall.allowedTCPPorts = [ 8080 ];

  system.stateVersion = "25.05";
}