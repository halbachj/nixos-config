{ pkgs, ... }:
pkgs.writeShellApplication {
  name = "nixos-installer";
  runtimeInputs = with pkgs; [
    gum
    git
    curl
    nixos-anywhere
    disko
  ];
  text = ''
    exec bash ${../../hosts/iso/installer.sh} "$@"
  '';
}
