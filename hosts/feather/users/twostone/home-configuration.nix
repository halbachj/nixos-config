# SPDX-FileCopyrightText: 2025 2025
# SPDX-FileContributor: Darragh Elliott
#
# SPDX-License-Identifier: MIT

# Curtesy to Darragh, who showed me NixOS

{
  flake,
  inputs,
  osConfig,
  ...
}:
{
  imports = [
    flake.homeModules.hostname
    flake.homeModules.common-base
    flake.homeModules.desktop-base
    flake.homeModules.desktop-base-extra
    flake.homeModules.desktop-niri-dms

    flake.homeModules.games
    flake.homeModules.desktop-uni

    # User specific
    flake.homeModules.users-twostone-common
    flake.homeModules.users-twostone-desktop

    # Personal editor
    flake.homeModules.anvim

    # Zen Browser Home Manager module
    inputs.zen-browser.homeModules.twilight

    # LaTeX terminal module
    flake.homeModules.latex-terminal
  ];

  programs.git.includes = [
    { path = osConfig.sops.templates."git-user.conf".path; }
  ];

  programs.latex-terminal = {
    enable = true;
    fullSetup = true;
    blockFontSize = 10;
    inlineScaleFactor = 0.75;
    inlinePadding = 0.01; # Slight padding
    blockPadding = 0.00; # Slight padding
  };

  home.stateVersion = "25.05";
  custom.hostname = "feather";

}
