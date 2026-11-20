{
  inputs,
  pkgs,
  system,
  ...
}:
{
  home.packages = with pkgs; [
    arduino-core
    arduino-ide
  ];
}
