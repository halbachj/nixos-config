# Niri + Dank Material Shell

Feather currently imports only `desktop-niri-dms`. Rebuild the system and log
into Niri. Niri starts through
`niri-session`, which provides its systemd session integration.

The two parts of this desktop are:

- `flake.nixosModules.desktop-niri-dms`: compositor, portals, XWayland satellite,
  lock-screen PAM service and session-selecting greeter.
- `flake.homeModules.desktop-niri-dms`: Niri configuration and a DMS service
  bound to `niri.service`.

To enable Sway again, add `flake.nixosModules.desktop-sway` to
`hosts/feather/configuration.nix` and
`flake.homeModules.desktop-sway` plus `flake.homeModules.desktop-sway-laptop`
to `hosts/feather/users/twostone/home-configuration.nix`. With both desktops
enabled, press **F2** in tuigreet to select Niri or Sway. The greeter remembers
the last selected session. For Sway-only, also remove the two
`desktop-niri-dms` imports.

Blueman is installed by the Sway module. Feather uses DMS's Bluetooth controls;
the shared Bluetooth/BlueZ and PipeWire configuration remains enabled. Obsidian
is installed for manual launch and has no background autostart service.

## Configuration

Edit `config.kdl` for compositor settings and keybindings. Niri reloads its
configuration automatically. Outputs are auto-detected; inspect them with
`niri msg outputs` before adding monitor-specific settings.

Home Manager declares the DMS includes and creates writable fragments for
`input`, `layout`, `outputs`, `binds`, and `windowrules` under
`~/.config/niri/dms/`. This completes their **First Time Setup** without asking
DMS to edit the read-only Home Manager configuration. Existing fragments are
preserved on rebuilds. Changes saved through DMS override the defaults in
`config.kdl`, so changing an overridden setting there requires updating the
corresponding DMS setting too. Missing DMS layout preferences are initialized
to the requested 1px outline and 6px corner radius.

On first activation, Home Manager seeds writable DMS settings and session state
with a dark purple theme, the existing wallpaper, 24-hour clock, and idle
locking after 200 seconds (displays off at 300 seconds, suspend at 600 seconds).
These idle timeouts match Sway on both AC and battery power and are reapplied
on every activation, including to existing settings files. DMS's additional
lock grace period is disabled, and locking before suspend is enabled.
Adjust other preferences through DMS settings (**Super+,**). Later rebuilds
preserve these files and your other changes:

- `~/.config/DankMaterialShell/settings.json`
- `~/.local/state/DankMaterialShell/session.json`

Application theme generation is disabled by default so the existing Home
Manager application themes stay consistent. DMS handles Niri's bar, launcher,
notifications, clipboard, lock screen and idle management. Sway keeps its own
bar, Rofi and Sway idle service.

Battery status is read through UPower, with automatic critical-battery actions
disabled. TLP remains responsible for power policy and charge thresholds;
`power-profiles-daemon` is not enabled. DMS automatic AC/battery profile
switching and low-battery power-saver switching are disabled in the initial
settings. The battery widget can show charge percentage and charging state.

Launcher icons resolve through DMS's icon theme chain, which follows the GTK
icon theme (`elementary-xfce-dark` in `desktop-base/gtk.nix`) and falls back to
hicolor plus loose `/share/pixmaps` icons. The pinned `dms-shell` 1.6.2 is
patched (see the overlay in `flake.nix`) to fix a missing `GSettings.js` import
that upstream also fixed: without it the icon theme probe crashes and themed
app icons fall back to letters.

## Main shortcuts

| Shortcut | Action |
| --- | --- |
| Super+Enter | Ghostty |
| Super+D / Super+Space | Application launcher |
| Super+V | Clipboard history |
| Super+Shift+I | Notifications |
| Super+, | DMS settings |
| Super+Shift+Y | Lock |
| Super+Shift+E | Power menu |
| Super+H/J/K/L or arrows | Focus |
| Super+Up/Down | Focus stacked window, or previous/next workspace at the edge |
| Super+Shift+H/J/K/L or arrows | Move column/window |
| Super+Shift+Up/Down | Move window within column, or to workspace above/below at the edge |
| Super+1…0 | Workspace 1…10 |
| Super+Shift+1…0 | Move column to workspace |
| Super+F | Fullscreen |
| Super+Shift+F | Toggle maximized column width (keep bar visible) |
| Super+Shift+Space | Floating toggle |
| Super+Tab | Overview |
| Super+R | Cycle column widths |
| Super+Shift+S / Print | Screenshot selection |
| Super+Shift+? | Shortcut overlay |

Volume, media and brightness keys are also configured. Niri is scrollable
tiling, so Sway's split/tabbed/stacked layouts do not map directly to it.

For troubleshooting, use `journalctl --user -u dms -b` and `dms doctor`.

While these new files are untracked, build with the path flake so Nix includes
them:

```sh
sudo nixos-rebuild switch --flake path:.#feather
```

Once the files are tracked by Git, the usual `--flake .#feather` works too.
