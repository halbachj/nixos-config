{ flake, lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    flake.nixosModules.server-base
    flake.nixosModules.server-docker
    flake.nixosModules.users-twostone
  ];

  networking.hostName = "cirrus";

  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
    efi.canTouchEfiVariables = lib.mkForce false;
    grub = {
      enable = true;
      device = "/dev/sda";
    };
  };

  home-manager.useGlobalPkgs = true;

  # Permit wheel users to import the locally built closures used by remote deployment.
  nix.settings.trusted-users = [ "@wheel" ];

  users.users.twostone.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsZLGKAJdFvd76p74eJpZQwvSXTGpdIwhnYSfHbi+cU"
  ];

  # Temporary: keep johann user until twostone access is verified
  users.users.johann = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsZLGKAJdFvd76p74eJpZQwvSXTGpdIwhnYSfHbi+cU"
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    mosh
    tmux
  ];

  system.stateVersion = "25.05";
}
