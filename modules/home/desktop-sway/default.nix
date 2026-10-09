{ config, osConfig, ... }:
{
  imports = [
    ./sway2.nix
    ./i3status-rs.nix
    ./swayidle.nix
    #./rofi.nix.bak
    ./rofi
  ];

  # Mako's package provides D-Bus activation. Keep it inside the Sway session
  # so an early notification in Niri cannot start it ahead of DMS.
  xdg.configFile."systemd/user/mako.service.d/session.conf".text = ''
    [Unit]
    Requisite=sway-session.target
    After=sway-session.target
    PartOf=sway-session.target
  '';
}
