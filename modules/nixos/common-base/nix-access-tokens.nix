# GitHub token for authenticated flake fetches (private inputs, rate limits).
#
# The token must never end up in the Nix store: nix.conf itself is a
# world-readable store path. Instead, sops renders it to /run/secrets and the
# user-level nix.conf pulls that file in with an `include` line (see
# modules/home/common-base/nix.nix).
{ config, ... }:
{
  sops.secrets.github_token = {
    sopsFile = ./secrets.yaml;
    key = "github_token";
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