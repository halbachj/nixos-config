{
  inputs,
  pkgs,
  ...
}: let
  matlab = inputs.matlab-nix.lib.mkMatlab {
    inherit pkgs;
    system = pkgs.stdenv.hostPlatform.system;
    programsMatlab = {
      release = "R2026a";
      sourceHash = "sha256-4ZmLkwLax+y7PBYgYZW1aVt9T2CBwqnL4k10PBcuOXE=";
      # audioread needs GStreamer 1.0 and its WAV/codec plugins at runtime.
      extraPkgs = with pkgs; [
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base
        gst_all_1.gst-plugins-good
        gst_all_1.gst-libav
      ];
      plugins.matlab2tikz = inputs.matlab-nix.matlabPlugins.${pkgs.stdenv.hostPlatform.system}.matlab2tikz;
      installedProducts = [
        "matlab"
        "simulink"
        "statisticsAndMachineLearning"
        "symbolicMath"
        "dspSystem"
        "audio"
        "controlSystem"
        "systemIdentification"
        "simscape"
        "simscapeElectrical"
        "communications"
        "fiveG"
        "lte"
        "wlan"
        "bluetooth"
        "satelliteCommunications"
        "rf"
        "antenna"
        "wirelessNetwork"
        "matlabCoder"
        "simulinkCoder"
        "uav"
        "aerospace"
        "optimization"
      ];
    };
  };
in {
  home.packages = [
    matlab
  ];

  xdg.desktopEntries.matlab = {
    name = "MATLAB";
    comment = "MATLAB R2026a";
    exec = "${matlab}/bin/matlab -desktop";
    terminal = false;
    categories = [
      "Development"
      "Science"
      "Math"
    ];
  };
}
