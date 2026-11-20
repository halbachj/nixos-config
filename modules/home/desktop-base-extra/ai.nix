{
  lib,
  pkgs,
  osConfig,
  ...
}:
{
  home.packages = [
    #pkgs.herdr
    pkgs.opencode
    pkgs.codex
  ];

  home.activation.opencodeConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ -f /run/secrets/rendered/opencode-config ]]; then
      $DRY_RUN_CMD mkdir -p "$HOME/.config/opencode"
      $DRY_RUN_CMD ln -sf /run/secrets/rendered/opencode-config "$HOME/.config/opencode/opencode.json"
    fi
  '';
}
