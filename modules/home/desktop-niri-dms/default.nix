{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Match Sway's idle policy on both AC and battery power.
  idleSettings = {
    lockPamPath = "/etc/pam.d/dankshell";
    lockBeforeSuspend = true;
    acLockTimeout = 200;
    acMonitorTimeout = 300;
    acSuspendTimeout = 600;
    batteryLockTimeout = 200;
    batteryMonitorTimeout = 300;
    batterySuspendTimeout = 600;
    # Lock at the timeout rather than adding DMS's default grace period.
    fadeToLockEnabled = false;
    acPostLockMonitorTimeout = 0;
    batteryPostLockMonitorTimeout = 0;
  };
  idleSettingsFile = (pkgs.formats.json { }).generate "dms-idle-settings.json" idleSettings;
  # Seed a writable settings file: changes made in DMS survive HM switches.
  settings = (pkgs.formats.json { }).generate "dms-settings.json" ({
    currentThemeName = "purple";
    fontFamily = "Inter";
    monoFontFamily = "JetBrainsMono Nerd Font";
    clockFormat = "24h";
    niriLayoutBorderSize = 1;
    niriLayoutRadiusOverride = 6;
    showBattery = true;
    showBatteryPercent = true;
    # Report battery status without automatically changing power profiles.
    acProfileName = "";
    batteryProfileName = "";
    batteryAutoPowerSaver = false;
    weatherEnabled = false;
    syncModeWithPortal = false;
    # Keep application themes under the existing Home Manager configuration.
    runDmsMatugenTemplates = false;
    runUserMatugenTemplates = false;
  } // idleSettings);
  session = (pkgs.formats.json { }).generate "dms-session.json" {
    isLightMode = false;
    wallpaperPath = "${../desktop-sway/background.jpg}";
  };
  # Existing installations predate these defaults. Fill missing keys only,
  # preserving any explicit layout choices made through DMS.
  seedLayoutDefaults = pkgs.writeShellScript "dms-layout-defaults" ''
    set -euo pipefail
    settingsFile="$1"
    if ${lib.getExe pkgs.jq} -e 'has("niriLayoutBorderSize") and has("niriLayoutRadiusOverride")' "$settingsFile" >/dev/null; then
      exit 0
    fi
    tmp="$(${pkgs.coreutils}/bin/mktemp "$settingsFile.XXXXXX")"
    trap '${pkgs.coreutils}/bin/rm -f "$tmp"' EXIT
    ${lib.getExe pkgs.jq} '{niriLayoutBorderSize: 1, niriLayoutRadiusOverride: 6} + .' "$settingsFile" > "$tmp"
    ${pkgs.coreutils}/bin/chmod --reference="$settingsFile" "$tmp"
    ${pkgs.coreutils}/bin/mv "$tmp" "$settingsFile"
  '';
  applyIdleSettings = pkgs.writeShellScript "dms-idle-settings" ''
    set -euo pipefail
    settingsFile="$1"
    tmp="$(${pkgs.coreutils}/bin/mktemp "$settingsFile.XXXXXX")"
    trap '${pkgs.coreutils}/bin/rm -f "$tmp"' EXIT
    ${lib.getExe pkgs.jq} --slurpfile idle ${idleSettingsFile} '. + $idle[0]' "$settingsFile" > "$tmp"
    ${pkgs.coreutils}/bin/chmod --reference="$settingsFile" "$tmp"
    ${pkgs.coreutils}/bin/mv "$tmp" "$settingsFile"
  '';
  runtimePackages = with pkgs; [
    dms-shell
    quickshell
    matugen
    cava
    dgop
    brightnessctl
    playerctl
    wl-clipboard
    coreutils
    bash
    niri
    systemd
  ];
in
{
  wayland.windowManager.niri = {
    enable = true;
    extraConfig = builtins.readFile ./config.kdl;
    # NixOS supplies the session units and portals.
    systemd.enable = false;
    portalPackage = null;
  };

  home.packages = with pkgs; [
    dms-shell
    quickshell
    matugen
    cava
    dgop
    brightnessctl
    playerctl
    wl-clipboard
    inter
  ];

  home.activation.dmsSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${config.xdg.configHome}/DankMaterialShell/settings.json" ]; then
      run mkdir -p "${config.xdg.configHome}/DankMaterialShell"
      run cp --no-clobber ${settings} "${config.xdg.configHome}/DankMaterialShell/settings.json"
      run chmod u+w "${config.xdg.configHome}/DankMaterialShell/settings.json"
    fi
    run ${applyIdleSettings} "${config.xdg.configHome}/DankMaterialShell/settings.json"
    if [ ! -e "${config.xdg.stateHome}/DankMaterialShell/session.json" ]; then
      run mkdir -p "${config.xdg.stateHome}/DankMaterialShell"
      run cp --no-clobber ${session} "${config.xdg.stateHome}/DankMaterialShell/session.json"
      run chmod u+w "${config.xdg.stateHome}/DankMaterialShell/session.json"
    fi
  '';

  home.activation.dmsNiriSetup = lib.hm.dag.entryAfter [ "dmsSettings" ] ''
    run mkdir -p "${config.xdg.configHome}/niri/dms"
    for fragment in input layout outputs binds windowrules; do
      fragmentPath="${config.xdg.configHome}/niri/dms/$fragment.kdl"
      if [ ! -e "$fragmentPath" ]; then
        run touch "$fragmentPath"
      fi
    done
    run ${seedLayoutDefaults} "${config.xdg.configHome}/DankMaterialShell/settings.json"
  '';

  systemd.user.services.dms = {
    Unit = {
      Description = "Dank Material Shell (Niri)";
      PartOf = [ "niri.service" ];
      After = [ "niri.service" ];
      Requisite = [ "niri.service" ];
      Conflicts = [ "mako.service" ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.Notifications";
      ExecStart = "${lib.getExe pkgs.dms-shell} run --session";
      Restart = "on-failure";
      RestartForceExitStatus = "TEMPFAIL";
      SuccessExitStatus = "TEMPFAIL";
      Environment = [
        "PATH=${lib.makeBinPath runtimePackages}:${config.home.profileDirectory}/bin:/run/current-system/sw/bin"
      ];
    };
    Install.WantedBy = [ "niri.service" ];
  };
}
