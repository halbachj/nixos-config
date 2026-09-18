{ pkgs, lib, ... }:
{
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
  security.unprivilegedUsernsClone = true;

  environment.systemPackages = with pkgs; [
    distrobox
    docker
    docker-compose
  ];
}
