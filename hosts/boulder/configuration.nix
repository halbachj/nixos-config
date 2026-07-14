{
  lib,
  inputs,
  flake,
  hostName,
  ...
}:
{
  imports = [
    # inputs.disko.nixosModules.disko
    # ./disks.nix

    flake.nixosModules.server-base
    flake.nixosModules.server-docker
  ];

  networking.hostName = "boulder";

  users.users.root.openssh.authorizedKeys.keys = [
    # TODO: add your public SSH key(s)
    # "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA..."
  ];

  system.stateVersion = "25.05";
}
