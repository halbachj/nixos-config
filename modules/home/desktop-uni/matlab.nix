{
  inputs,
  pkgs,
  ...
}:
let
  matlab = inputs.matlab-nix.lib.mkMatlab {
      system = pkgs.stdenv.hostPlatform.system;
      programsMatlab = {
        release = "R2026a";
        sourceHash = "sha256-chuxHrXeyERVh8Cx+BNOq/U/xLBXJgIEYoXHbE0X+Sc=";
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
        ];
      };
    };
in
{
  home.packages = [
    matlab
  ];

  xdg.desktopEntries.matlab = {
    name = "MATLAB";
    comment = "MATLAB R2026a";
    exec = "${matlab}/bin/matlab -desktop";
    terminal = false;
    categories = [ "Development" "Science" "Math" ];
  };
}
