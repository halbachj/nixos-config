{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    age
    sops
  ];

  sops.secrets.user_password = {
    neededForUsers = true;
    sopsFile = ../../../secrets/twostone.yaml;
  };

  # Git identity comes from the user sops file. Rendering it as a config
  # include keeps the values out of the Nix store.
  sops.secrets.git_name = {
    sopsFile = ../../../secrets/twostone.yaml;
  };
  sops.secrets.git_email = {
    sopsFile = ../../../secrets/twostone.yaml;
  };

  sops.templates."git-user.conf" = {
    content = ''
      [user]
        name = ${config.sops.placeholder.git_name}
        email = ${config.sops.placeholder.git_email}
    '';
    owner = "twostone";
    group = "users";
    mode = "0400";
  };
}
