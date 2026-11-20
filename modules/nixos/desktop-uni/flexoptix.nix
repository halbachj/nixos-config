{ pkgs, lib, ... }:
{
  programs.flexoptix-app.enable = true;

  # Workaround for the router not resolving local IP addresses.
  networking.hosts = {
    "127.0.0.1" = [ "oauth.reconfigure.me" ];
    "::1" = [ "oauth.reconfigure.me" ];
  };
}
