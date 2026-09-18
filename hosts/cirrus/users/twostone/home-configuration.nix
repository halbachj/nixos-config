{ flake, inputs, pkgs, ... }:
{
  imports = [
    flake.homeModules.hostname
    flake.homeModules.common-base
    flake.homeModules.users-twostone-common
    flake.homeModules.anvim
    inputs.hermes-agent.homeManagerModules.default
  ];

  home.packages = [
    pkgs.herdr
    pkgs.opencode
  ];

  programs.hermes-agent.enable = true;

  services.hermes-agent = {
    enable = true;
    settings.model = {
      provider = "custom";
      default = "gemma4-q4km:latest";
      base_url = "http://10.10.10.9:11436/v1";
    };
  };

  programs.tmux = {
    enable = true;
    mouse = true;
  };

  home.stateVersion = "25.05";
  custom.hostname = "cirrus";
}
