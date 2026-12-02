{ config, ... }:
{
  # The GitHub tokens are personal secrets. They are kept out of the Nix store:
  # nix.conf itself is world-readable, so sops renders them to /run/secrets and
  # nix.conf includes that file.
  sops.secrets.github_token = {
    sopsFile = ../../../secrets/nix-access-tokens.yaml;
  };

  # Second token, for repositories owned by the EirSpace-Ireland organisation.
  # Nix matches `host/path` entries against the prefix of the input URL, so both
  # github.com tokens can be used at once (upstream Nix >= 2.26; Lix ignores the
  # path form and falls back to github_token, which has no org access).
  sops.secrets.github_org_token = {
    sopsFile = ../../../secrets/nix-access-tokens.yaml;
  };

  sops.templates."nix-access-tokens.conf" = {
    content = ''
      access-tokens = github.com=${config.sops.placeholder.github_token} github.com/EirSpace-Ireland=${config.sops.placeholder.github_org_token}
    '';
    owner = "twostone";
    group = "users";
    mode = "0400";
    # Cobble includes this file from the system nix.conf, which the daemon
    # reads at startup; restart it when a token changes.
    restartUnits = [ "nix-daemon.service" ];
  };
}
