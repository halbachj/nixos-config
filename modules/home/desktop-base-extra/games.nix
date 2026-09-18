{
  inputs,
  pkgs,
  system,
  ...
}:
{
  home.packages = with pkgs; [
    #veloren
    airshipper
    #mindustry # broken in current nixos-unstable (jnigen "cannot find crti.o"), see nixpkgs#510140
    endless-sky
    moonlight-qt
    bsdgames
  ];
}
