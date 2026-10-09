{
  config,
  inputs,
  lib,
  pkgs,
  flake,
  ...
}:
{
  gtk = {
    enable = true;
    iconTheme = {
      # Must match the directory name shipped by the theme package exactly
      # (lowercase); GTK and DMS's icon lookup are case-sensitive. The
      # elementary-xfce-dark theme inherits elementary-xfce and hicolor.
      name = "elementary-xfce-dark";
      package = pkgs.elementary-xfce-icon-theme;
    };

    theme = {
      name = "Adwaita-dark";
    };

    gtk3.extraConfig = {
      Settings = ''
        gtk-application-prefer-dark-theme=1
      '';
    };

    gtk4 = {
      theme = config.gtk.theme;
      extraConfig = {
        Settings = ''
          gtk-application-prefer-dark-theme=1
        '';
      };
    };
  };

}
