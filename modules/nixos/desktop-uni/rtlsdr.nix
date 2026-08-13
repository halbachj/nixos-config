{ pkgs, ... }:
{
  services.udev.packages = [ pkgs.rtl-sdr ];
}
