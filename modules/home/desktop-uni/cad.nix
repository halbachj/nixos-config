{
  inputs,
  pkgs,
  ...
}:
let
  openvsp = inputs.openvsp.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{

  home.packages = with pkgs; [
    #freecad # vtk not compiling
    kicad
    xflr5
    openvsp
    # OpenVSP shells out to ffmpeg to encode recorded animation/video.
    ffmpeg
  ];

  # Upstream ships its desktop file under share/xflr5 with hardcoded
  # /usr/local paths, so it never reaches the application menu.
  xdg.desktopEntries.xflr5 = {
    name = "XFLR5";
    genericName = "Airfoil and wing analysis";
    comment = "Analysis tool for airfoils, wings and planes";
    exec = "${pkgs.xflr5}/bin/xflr5";
    icon = "${pkgs.xflr5}/share/xflr5/xflr5.png";
    categories = [
      "Science"
      "Math"
    ];
  };

  # The Ubuntu package contains no desktop file either.
  xdg.desktopEntries.openvsp = {
    name = "OpenVSP";
    genericName = "Aircraft geometry";
    comment = "Parametric aircraft geometry tool";
    exec = "${openvsp}/bin/vsp %f";
    icon = "${openvsp}/share/pixmaps/openvsp.png";
    categories = [
      "Science"
      "Engineering"
      "Graphics"
    ];
  };

}
