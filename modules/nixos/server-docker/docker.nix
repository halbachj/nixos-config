{ pkgs, lib, ... }:
{
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
  environment.systemPackages = with pkgs; [
    distrobox
    docker
    docker-compose
  ];
}
