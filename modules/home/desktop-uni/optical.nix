{
  inputs,
  pkgs,
  system,
  ...
}: {
  home.packages = with pkgs; [
    python313Packages.torch
  ];
}
