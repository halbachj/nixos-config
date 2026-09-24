{
  inputs,
  config,
  pkgs,
  ...
}:
{
  imports = [
    inputs.matlab-nix.nixosModules.matlab
  ];

  programs.matlab = {
    release = "R2026a";
    installedProducts = [ "matlab" ];
  };

  environment.systemPackages = [
    (inputs.matlab-nix.lib.mkMatlab {
      system = pkgs.stdenv.hostPlatform.system;
      programsMatlab = config.programs.matlab;
    })
  ];
}
