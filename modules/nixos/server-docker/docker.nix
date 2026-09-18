{ pkgs, lib, ... }:
{
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
    storageDriver = "overlay2";
  };
  security.unprivilegedUsernsClone = true;

  users.users.twostone.extraGroups = [ "docker" ];

  environment.systemPackages = with pkgs; [
    distrobox
    docker
    docker-compose
  ];
}
