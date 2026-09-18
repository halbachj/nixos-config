{
  inputs,
  pkgs,
  system,
  ...
}:
{
  home.packages = with pkgs; [
    pavucontrol
    playerctl
  ];
}
