#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
nix build '.#installer' && sudo ./result/bin/nixos-installer "$@"
