{ config, ... }:
{
  # The GitHub token is a personal secret; this module is imported only by
  # feather. It is kept out of the Nix store: nix.conf itself is world-readable,
  # so sops renders it to /run/secrets and the user-level nix.conf includes it.
  sops.secrets.github_token = {
    sopsFile = ../../../secrets/twostone.yaml;
  };

  sops.templates."nix-access-tokens.conf" = {
    content = ''
      access-tokens = github.com=${config.sops.placeholder.github_token}
    '';
    owner = "twostone";
    group = "users";
    mode = "0400";
  };
}
