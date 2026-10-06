#!/usr/bin/env bash
set -euo pipefail

GITHUB_REPO="https://github.com/halbachj/nixos-config"
WORK_DIR="/tmp/nixos-install"

export GIT_AUTHOR_NAME="nixos-installer"
export GIT_AUTHOR_EMAIL="installer@nixos"
export GIT_COMMITTER_NAME="nixos-installer"
export GIT_COMMITTER_EMAIL="installer@nixos"

HAS_GUM=false
command -v gum &>/dev/null && HAS_GUM=true

prompt_input() {
  local prompt="$1"
  local placeholder="${2:-}"
  if $HAS_GUM; then
    gum input --prompt "$prompt " --placeholder "$placeholder"
  else
    read -r -p "$prompt [$placeholder]: " val
    echo "${val:-$placeholder}"
  fi
}

prompt_confirm() {
  local msg="$1"
  if $HAS_GUM; then
    gum confirm "$msg"
  else
    echo "$msg [y/N]"
    read -r val
    [[ "$val" =~ ^[yY] ]]
  fi
}

prompt_choose_multi() {
  local header="$1"
  shift
  local items=("$@")
  if $HAS_GUM; then
    printf "%s\n" "${items[@]}" | gum choose --no-limit --height ${#items[@]}
  else
    echo ""
    echo "  $header"
    echo ""
    for i in "${!items[@]}"; do
      printf "    %2d) %s\n" "$((i+1))" "${items[$i]}"
    done
    echo ""
    echo "    Enter numbers separated by commas or spaces (e.g. 1,3,5 or 1 3 5)"
    echo "    a = all, d = done"
    echo ""
    picks=()
    while true; do
      read -r -p "    Select: " sel
      sel="${sel//,/ }"
      [[ "$sel" == "d" ]] && break
      [[ "$sel" == "a" ]] && { printf "%s\n" "${items[@]}"; return; }
      local any=false
      for num in $sel; do
        if [[ "$num" =~ ^[0-9]+$ ]] && (( num >= 1 && num <= ${#items[@]} )); then
          picks+=("${items[$((num-1))]}")
          any=true
        fi
      done
      $any && break
    done
    printf "%s\n" "${picks[@]}"
  fi
}

configure_network() {
  echo ""
  echo "--- Network Setup ---"
  echo "  1) Use DHCP (recommended for wired networks)"
  echo "  2) Configure network with NetworkManager (Wi-Fi or static IPv4)"
  echo ""

  local choice
  choice=$(prompt_input "Select network setup (1-2):" "1")
  case "$choice" in
    1|dhcp)
      echo "[*] Waiting for DHCP..."
      sleep 3
      ;;
    2|networkmanager|nmtui)
      echo "[*] Opening NetworkManager. Use 'Activate a connection' for Wi-Fi or"
      echo "    'Edit a connection' to configure static IPv4, gateway, or DNS."
      nmtui
      ;;
    *)
      echo "Error: select 1 for DHCP or 2 for NetworkManager setup"
      exit 1
      ;;
  esac
}

configure_server_network() {
  echo ""
  echo "--- Installed Server Network ---"
  echo "  1) DHCP (recommended when the network assigns addresses)"
  echo "  2) Static IPv4 with systemd-networkd"
  echo ""

  local choice interface address gateway dns dns_nix
  choice=$(prompt_input "Select installed server network (1-2):" "1")
  case "$choice" in
    1|dhcp)
      SERVER_NETWORK_CONFIG=""
      echo "[*] The installed server will use DHCP."
      ;;
    2|static)
      echo "Available interfaces:"
      ip -o link show | awk -F': ' '{print "  " $2}'
      echo ""
      interface=$(prompt_input "Interface:" "eno1")
      address=$(prompt_input "IPv4 address with prefix (e.g. 192.0.2.10/24):" "")
      gateway=$(prompt_input "IPv4 gateway:" "")
      dns=$(prompt_input "DNS servers, separated by spaces:" "1.1.1.1 9.9.9.9")

      if [[ -z "$interface" || -z "$address" || -z "$gateway" || -z "$dns" ]]; then
        echo "Error: interface, address, gateway, and DNS are required for static networking"
        exit 1
      fi

      dns_nix=""
      for server in $dns; do
        dns_nix+="\"$server\" "
      done

      SERVER_NETWORK_CONFIG=$(cat <<EOF
  networking.useDHCP = false;
  systemd.network.networks."10-uplink" = {
    matchConfig.Name = "$interface";
    address = [ "$address" ];
    routes = [ { routeConfig.Gateway = "$gateway"; } ];
    networkConfig.DNS = [ $dns_nix ];
  };
EOF
)
      echo "[*] Static networking will be written for $interface."
      ;;
    *)
      echo "Error: select 1 for DHCP or 2 for static IPv4"
      exit 1
      ;;
  esac
}

usage() {
  cat <<EOF
Usage: sudo nixos-installer [OPTIONS]

Semi-automated NixOS installer using your nixos-config.

Modes:
  local   Install on this machine (default). Partitions with disko,
          installs with nixos-install.
  remote  Install on a remote machine via SSH. Uses nixos-anywhere.

Profiles:
  server  Guided server installation. Creates a minimal server with the
          twostone account and SSH access. This is the ISO default.
  custom  Choose individual NixOS and Home Manager modules (default when
          running the installer manually without --profile).

Options:
  --profile server|custom  Installation profile (default: custom)
  --hostname HOST     Target hostname (prompts if omitted)
  --disk DISK         Target disk device, e.g. /dev/nvme0n1 (prompts if omitted)
  --ssh-target HOST   SSH target for remote install, e.g. root@10.0.0.1
  --sops-key FILE     Path to age key file for sops secret decryption
  --mode local|remote Install mode (default: local)
  --help              Show this help

Examples:
  sudo nixos-installer --profile server
  sudo nixos-installer --mode remote --hostname myserver --disk /dev/sda --ssh-target root@10.0.0.1
EOF
}

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Error: must run as root (use sudo)"
  exit 1
fi

HOSTNAME=""
DISK=""
SSH_TARGET=""
SOPS_KEY=""
INSTALL_MODE=""
PROFILE="custom"
SERVER_NETWORK_CONFIG=""
ISO_TAILSCALE_AUTH_KEY=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --profile) PROFILE="$2"; shift 2 ;;
    --hostname) HOSTNAME="$2"; shift 2 ;;
    --disk) DISK="$2"; shift 2 ;;
    --ssh-target) SSH_TARGET="$2"; shift 2 ;;
    --sops-key) SOPS_KEY="$2"; shift 2 ;;
    --mode) INSTALL_MODE="$2"; shift 2 ;;
    --help) usage; exit 0 ;;
    *) echo "Error: unknown option $1"; usage; exit 1 ;;
  esac
done

if [[ "$PROFILE" != "server" && "$PROFILE" != "custom" ]]; then
  echo "Error: --profile must be server or custom"
  exit 1
fi

if [[ "$PROFILE" == "server" && -n "$INSTALL_MODE" && "$INSTALL_MODE" != "local" ]]; then
  echo "Error: the server profile installs the machine booted from this ISO"
  exit 1
fi

if [[ "$PROFILE" == "server" ]]; then
  INSTALL_MODE="local"
fi

echo ""
echo "  NixOS Config Installer"
echo "========================="
echo "  Profile: $PROFILE"
echo ""

configure_network
if [[ "$PROFILE" == "server" ]]; then
  configure_server_network
fi

echo "[*] Checking network connectivity..."
if ! curl -s --max-time 5 https://nixos.org &>/dev/null; then
  echo "[!] No network connectivity. NixOS installation requires internet."
  echo "    Connect to a network and re-run."
  exit 1
fi
echo "[ok] Network OK"

if [[ -s /iso/tailscale-auth-key ]]; then
  ISO_TAILSCALE_AUTH_KEY="/iso/tailscale-auth-key"
elif [[ -s /tailscale-auth-key ]]; then
  ISO_TAILSCALE_AUTH_KEY="/tailscale-auth-key"
fi

if [[ "$PROFILE" == "server" && -z "$ISO_TAILSCALE_AUTH_KEY" ]]; then
  echo "Error: this ISO has no Tailscale auth key. Rebuild it with TAILSCALE_AUTH_KEY_FILE set."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "[*] Getting config..."
rm -rf "$WORK_DIR"
if [[ -d "/iso/nixos-config" ]]; then
  echo "[*] Using the configuration embedded in this ISO"
  mkdir -p "$WORK_DIR"
  cp -a /iso/nixos-config/. "$WORK_DIR"
  find "$WORK_DIR" -name .git -type d -prune -exec rm -rf {} + 2>/dev/null || true
  (cd "$WORK_DIR" && git init -q && git add -A && git commit -q -m "init")
elif [[ -d "/nixos-config" ]]; then
  echo "[*] Using the configuration embedded in this ISO"
  mkdir -p "$WORK_DIR"
  cp -a /nixos-config/. "$WORK_DIR"
  find "$WORK_DIR" -name .git -type d -prune -exec rm -rf {} + 2>/dev/null || true
  (cd "$WORK_DIR" && git init -q && git add -A && git commit -q -m "init")
elif git clone --depth 1 "$GITHUB_REPO" "$WORK_DIR" 2>/dev/null; then
  echo "[ok] Config cloned from GitHub"
elif [[ -f "$SCRIPT_DIR/flake.nix" ]]; then
  echo "[*] Using local config at $SCRIPT_DIR"
  mkdir -p "$WORK_DIR"
  cp -a "$SCRIPT_DIR/." "$WORK_DIR"
  find "$WORK_DIR" -name .git -type d -prune -exec rm -rf {} + 2>/dev/null || true
  (cd "$WORK_DIR" && git init -q && git add -A && git commit -q -m "init")
else
  echo "[!] No config source available!"
  exit 1
fi

cd "$WORK_DIR"

echo "[*] Fixing local path inputs in flake.nix..."
FIXED=false
if grep -q '#url = "github:halbachj/anvim"' flake.nix; then
  sed -i 's|#url = "github:halbachj/anvim"|url = "github:halbachj/anvim"|' flake.nix
  sed -i 's|url = "path:/home/twostone/Projects/anvim"|#url = "path:/home/twostone/Projects/anvim"|' flake.nix
  FIXED=true
fi
if grep -q 'path:/home/twostone/Projects/ed_digilent_adept' flake.nix; then
  mkdir -p vendor/ed_digilent_adept
  sed -i 's|url = "path:/home/twostone/Projects/ed_digilent_adept"|url = "path:./vendor/ed_digilent_adept"|' flake.nix
  FIXED=true
fi
if $FIXED; then
  git add flake.nix flake.lock
  git commit -q -m "Fix path inputs for installation"
  echo "[ok] Path inputs fixed"
else
  echo "[ok] No path input fixes needed"
fi

if [[ -z "$INSTALL_MODE" ]]; then
  echo ""
  echo "Install mode:"
  echo "  1) local"
  echo "  2) remote"
  INSTALL_MODE=$(prompt_input "Select (1-2)" "1")
  case "$INSTALL_MODE" in
    1|local) INSTALL_MODE="local" ;;
    2|remote) INSTALL_MODE="remote" ;;
    *) INSTALL_MODE="local" ;;
  esac
fi

if [[ "$INSTALL_MODE" == "remote" ]]; then
  if [[ -z "$SSH_TARGET" ]]; then
    echo ""
    SSH_TARGET=$(prompt_input "SSH target:" "root@10.0.0.1")
  fi
  if [[ -z "$SSH_TARGET" ]]; then
    echo "[!] SSH target cannot be empty"
    exit 1
  fi
fi

if [[ -z "$HOSTNAME" ]]; then
  echo ""
  echo "Existing hosts:"
  ls -1 hosts/ 2>/dev/null | grep -v iso || echo "  (none)"
  echo ""
  if [[ "$PROFILE" == "server" ]]; then
    HOSTNAME=$(prompt_input "Server hostname:" "server")
  else
    HOSTNAME=$(prompt_input "New hostname:" "my-host")
  fi
fi

if [[ -z "$HOSTNAME" ]]; then
  echo "[!] Hostname cannot be empty"
  exit 1
fi

if [[ -d "hosts/$HOSTNAME" ]]; then
  echo ""
  if prompt_confirm "Host '$HOSTNAME' already exists. Overwrite?"; then
    rm -rf "hosts/$HOSTNAME"
  else
    echo "[!] Aborted"
    exit 1
  fi
fi

if [[ -z "$DISK" ]]; then
  echo ""
  if [[ "$INSTALL_MODE" == "remote" && -n "$SSH_TARGET" ]]; then
    echo "Available disks on remote ($SSH_TARGET):"
    ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 "$SSH_TARGET" \
      "lsblk -d -n -o NAME,SIZE,MODEL,TYPE 2>/dev/null | grep disk || lsblk -d -n -o NAME,SIZE,TYPE 2>/dev/null | grep disk" \
      2>/dev/null || echo "  (could not query remote)"
  elif [[ "$INSTALL_MODE" == "local" ]]; then
    echo "Available disks:"
    lsblk -d -n -o NAME,SIZE,MODEL,TYPE 2>/dev/null | grep disk || {
      lsblk -d -n -o NAME,SIZE,TYPE 2>/dev/null | grep disk
    }
  fi
  echo ""
  DISK=$(prompt_input "Target disk:" "/dev/nvme0n1")
fi

if [[ "$INSTALL_MODE" == "local" && ! -b "$DISK" ]]; then
  echo "[!] $DISK is not a block device"
  exit 1
fi

SERVER_BOOTLOADER=""
if [[ "$PROFILE" == "server" && ! -d /sys/firmware/efi ]]; then
  SERVER_BOOTLOADER=$(cat <<EOF
  boot.loader = {
    efi.canTouchEfiVariables = false;
    systemd-boot.enable = false;
    grub = {
      enable = true;
      device = "$DISK";
    };
  };
EOF
)
  echo "[*] BIOS boot detected; configuring GRUB."
fi

SELECTED_NIXOS_NAMES=()
SELECTED_HOME_NAMES=()
BASE_MODULE="flake.nixosModules.common-base"
HOME_MANAGER_CONFIG="  home-manager.useGlobalPkgs = true;"

if [[ "$PROFILE" == "server" ]]; then
  BASE_MODULE="flake.nixosModules.server-base"
  HOME_MANAGER_CONFIG=""
  echo ""
  echo "[*] Using the minimal server profile with SSH access for twostone."
else
  echo ""
  echo "--- NixOS Modules ---"
  NIXOS_MODULES=(
    "desktop-base       Desktop environment (fonts, sound, power)"
    "desktop-base-extra  Extra desktop (flatpak, printing, wine)"
    "desktop-sway        Sway window manager + greetd"
    "desktop-uni         University tools (digilent, flexoptix)"
    "desktop-games       Steam gaming"
    "laptop-base         Laptop config (tlp, backlight, webcam)"
    "server-docker       Podman/Docker containers"
  )
  SELECTED_NIXOS=$(prompt_choose_multi "NixOS modules (space to toggle):" "${NIXOS_MODULES[@]}")
  while IFS= read -r line; do
    [[ -n "$line" ]] && SELECTED_NIXOS_NAMES+=("$(echo "$line" | awk '{print $1}')")
  done <<< "$SELECTED_NIXOS"

  echo ""
  echo "--- Home Manager Modules ---"
  HOME_MODULES=(
    "desktop-base       Desktop home (ghostty, neovim, browsers)"
    "desktop-base-extra  Extra desktop home (flatpak, spicetify, discord)"
    "desktop-sway        Sway home config"
    "desktop-sway-laptop Sway laptop overrides"
    "desktop-uni         University home packages"
    "games               Minecraft launcher"
    "latex-terminal      LaTeX terminal rendering"
    "users-twostone-desktop Desktop user config (email, keepassxc)"
  )
  SELECTED_HOME=$(prompt_choose_multi "Home-manager modules (space to toggle):" "${HOME_MODULES[@]}")
  while IFS= read -r line; do
    [[ -n "$line" ]] && SELECTED_HOME_NAMES+=("$(echo "$line" | awk '{print $1}')")
  done <<< "$SELECTED_HOME"
fi

echo ""
echo "--- Summary ---"
echo "  Profile:       $PROFILE"
echo "  Mode:          $INSTALL_MODE"
echo "  Hostname:      $HOSTNAME"
echo "  Disk:          $DISK"
if [[ "$INSTALL_MODE" == "remote" ]]; then
  echo "  SSH target:    $SSH_TARGET"
fi
echo "  NixOS modules: ${SELECTED_NIXOS_NAMES[*]:-(none)}"
echo "  Home modules:  ${SELECTED_HOME_NAMES[*]:-(none)}"
echo ""

if ! prompt_confirm "THIS WILL ERASE ALL DATA ON $DISK. Proceed?"; then
  echo "[!] Aborted"
  exit 1
fi

HOST_DIR="hosts/$HOSTNAME"
mkdir -p "$HOST_DIR"

NIXOS_IMPORTS=""
for mod in "${SELECTED_NIXOS_NAMES[@]+"${SELECTED_NIXOS_NAMES[@]}"}"; do
  NIXOS_IMPORTS="${NIXOS_IMPORTS}
    flake.nixosModules.$mod"
done

HOME_IMPORTS=""
for mod in "${SELECTED_HOME_NAMES[@]+"${SELECTED_HOME_NAMES[@]}"}"; do
  HOME_IMPORTS="${HOME_IMPORTS}
    flake.homeModules.$mod"
done

cat > "$HOST_DIR/configuration.nix" <<CONF
{
  inputs,
  flake,
  hostName,
  lib,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.disko
    { _module.args.mainDisk = "$DISK"; }
    ./disks.nix
    ./hardware-configuration.nix

    inputs.nixos-facter-modules.nixosModules.facter
    { config.facter.reportPath = ./facter.json; }

    $BASE_MODULE${NIXOS_IMPORTS}

    flake.nixosModules.users-twostone
  ];

  disabledModules = [
    "\${inputs.nixos-facter-modules}/modules/nixos/system.nix"
  ];
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  $HOME_MANAGER_CONFIG
  networking.hostName = "$HOSTNAME";
  users.users.twostone.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsZLGKAJdFvd76p74eJpZQwvSXTGpdIwhnYSfHbi+cU"
  ];
  $SERVER_BOOTLOADER
  $SERVER_NETWORK_CONFIG
  sops.age.generateKey = false;
  system.stateVersion = "25.05";
}
CONF

cat > "$HOST_DIR/disks.nix" <<'DISKS'
{
  lib,
  mainDisk ? "/dev/vda",
  ...
}:
{
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        device = mainDisk;
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "2000M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            BIOS = {
              size = "1M";
              type = "EF02";
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
    };
  };
}
DISKS

if [[ "$PROFILE" != "server" ]]; then
  mkdir -p "$HOST_DIR/users/twostone"
  cat > "$HOST_DIR/users/twostone/home-configuration.nix" <<HOMECONF
{
  flake,
  inputs,
  ...
}:
{
  imports = [
    flake.homeModules.hostname
    flake.homeModules.common-base${HOME_IMPORTS}

    flake.homeModules.users-twostone-common
  ];

  home.stateVersion = "25.05";
  custom.hostname = "$HOSTNAME";
}
HOMECONF
fi

echo ""
echo "[*] Generating hardware configuration..."
nixos-generate-config --no-filesystems --show-hardware-config > "$HOST_DIR/hardware-configuration.nix" 2>/dev/null || true

echo "[*] Generating hardware report..."
nixos-facter > "$HOST_DIR/facter.json" 2>/dev/null || echo '{}' > "$HOST_DIR/facter.json"

git add "$HOST_DIR"
git commit -q -m "Add host $HOSTNAME"

# --- Deploy sops key (shared logic) ---
deploy_sops_key() {
  local target="$1"
  mkdir -p "$target/var/lib/sops-nix"
  KEY_DEPLOYED=false

  if [[ -n "$SOPS_KEY" && -f "$SOPS_KEY" ]]; then
    cp "$SOPS_KEY" "$target/var/lib/sops-nix/key.txt"
    chmod 600 "$target/var/lib/sops-nix/key.txt"
    echo "[ok] Key deployed from $SOPS_KEY"
    KEY_DEPLOYED=true
  else
    KEY_FILE=$(prompt_input "Path to sops age key (or press Enter to skip):" "/home/twostone/.config/sops/age/keys.txt")
    if [[ -n "$KEY_FILE" && -f "$KEY_FILE" ]]; then
      cp "$KEY_FILE" "$target/var/lib/sops-nix/key.txt"
      chmod 600 "$target/var/lib/sops-nix/key.txt"
      echo "[ok] Key deployed from $KEY_FILE"
      KEY_DEPLOYED=true
    fi
  fi

  if [[ "$KEY_DEPLOYED" != true ]]; then
    echo "[!] No sops key deployed. Sops secrets will NOT decrypt until you manually place"
    echo "    your age private key at /var/lib/sops-nix/key.txt and rebuild."
  fi
}

if [[ "$INSTALL_MODE" == "local" ]]; then
  echo ""
  echo "[*] Partitioning $DISK..."
  disko --mode destroy,format,mount --argstr mainDisk "$DISK" "$HOST_DIR/disks.nix"

  if [[ "$PROFILE" != "server" ]]; then
    deploy_sops_key "/mnt"
  else
    install -Dm600 "$ISO_TAILSCALE_AUTH_KEY" /mnt/var/lib/tailscale/auth-key
  fi

  echo "[*] Setting up config in home directory..."
  mkdir -p /mnt/home/twostone
  cp -a "$WORK_DIR" /mnt/home/twostone/nixos-config
  chown -R 1000:100 /mnt/home/twostone/nixos-config

  echo ""
  echo "[*] Installing NixOS (this will take a while)..."
  nixos-install --flake ".#$HOSTNAME" --no-root-passwd

  echo ""
  echo "Installation complete!"
  echo "Reboot with: reboot"

else
  echo ""
  echo "[*] Testing SSH connectivity to $SSH_TARGET..."
  if ! ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=10 "$SSH_TARGET" exit 2>/dev/null; then
    echo "[!] Cannot connect to $SSH_TARGET"
    exit 1
  fi
  echo "[ok] SSH OK"

  EXTRA_FILES=$(mktemp -d)
  deploy_sops_key "$EXTRA_FILES"

  echo ""
  echo "[*] Installing NixOS on $SSH_TARGET via nixos-anywhere..."
  nixos-anywhere \
    --flake ".#$HOSTNAME" \
    --extra-files "$EXTRA_FILES" \
    --generate-hardware-config nixos-generate-config "$HOST_DIR/hardware-configuration.nix" \
    --target-host "$SSH_TARGET"

  rm -rf "$EXTRA_FILES"

  echo ""
  echo "Installation complete on $SSH_TARGET!"
fi
