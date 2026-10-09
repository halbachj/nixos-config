{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    wl-clipboard
    waypipe
  ];

  security.polkit.enable = true;
  security.pam.services.dankshell = { };
  services.accounts-daemon.enable = true;
  services.gnome.gnome-keyring.enable = true;

  # DMS reads battery status through UPower; TLP owns power policy.
  services.upower = {
    enable = true;
    criticalPowerAction = "Ignore";
    allowRiskyCriticalPowerAction = true;
  };

  # Discover all installed Wayland sessions, including Sway when enabled.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = lib.mkForce (
        "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session"
        + " --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
        + " --cmd niri-session"
      );
      user = "greeter";
    };
  };
}
