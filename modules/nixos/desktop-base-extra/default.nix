# SPDX-FileCopyrightText: 2024 2025
# SPDX-FileContributor: Darragh Elliott
#
# SPDX-License-Identifier: MIT

# Curtesy to Darragh, who showed me NixOS
# https://codeberg.org/delliott/nixos-config

{ ... }:
{
  imports = [
    ./flatpak.nix
    ./printing.nix
    ./wine.nix
    ./virtualisation.nix
    ./misc.nix
    ./openvpn.nix
    ./kdeconnect-firewall.nix
    ./android.nix
    ./miracast.nix
  ];
}
