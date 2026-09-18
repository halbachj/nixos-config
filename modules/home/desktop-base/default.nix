# SPDX-FileCopyrightText: 2024 2024
# SPDX-FileContributor: Darragh Elliott
#
# SPDX-License-Identifier: MIT

# Curtesy to Darragh, who showed me NixOS

{ ... }:
{
  imports = [
    ./ghostty.nix
    ./editor.nix
    ./mozilla.nix
    ./zen-browser.nix
    ./chrome.nix
    #./browser.nix
    ./gtk.nix
  ];
}
