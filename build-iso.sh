#!/usr/bin/env bash

# Script to built iso

set -euo pipefail

if [[ -z "${TAILSCALE_AUTH_KEY_FILE:-}" || ! -f "$TAILSCALE_AUTH_KEY_FILE" ]]; then
  echo "Error: set TAILSCALE_AUTH_KEY_FILE to a readable file containing a Tailscale auth key."
  exit 1
fi

echo "[*] Building NixOS installer ISO..."
TAILSCALE_AUTH_KEY_FILE="$TAILSCALE_AUTH_KEY_FILE" \
  nix build --impure .#nixosConfigurations.iso.config.system.build.isoImage

echo ""
echo "[ok] ISO built successfully!"
echo "    Image: result/iso/*.iso"
echo ""
echo "Flash to a USB drive with:"
echo "  sudo dd if=result/iso/*.iso of=/dev/sdX bs=4M status=progress conv=fsync"
echo ""
echo "Boot from the USB drive. The guided server installer starts automatically."
echo "It asks for the hostname, target disk, and final erase confirmation."
