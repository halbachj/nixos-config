# SPDX-FileCopyrightText: 2024
# SPDX-License-Identifier: MIT

{
  config,
  osConfig,
  pkgs,
  ...
}:
let
  modifier = "Mod4";
  left = "h";
  down = "j";
  up = "k";
  right = "l";
  resizeAmount = "30px";
  menu = "rofi -show drun";
  #filebrowser = "nemo";
  webbrowser = "zen";
  #webbrowserPersistent = "firefox";
  musicplayer = "spotify";
  background = "./background.jpg";
in
{
  home = {
    file = {
      ".config/sway/background.jpg".source = ./background.jpg;
      #".config/sway/drive-mount.sh".source = ./drive-mount.sh;
      #".config/sway/drive-unmount.sh".source = ./drive-unmount.sh;
      #".config/sway/scan-barcode.sh".source = ./scan-barcode.sh;
      #".config/sway/color-picker.sh".source = builtins.fetchurl {
      #  url = https://raw.githubusercontent.com/jgmdev/wl-color-picker/main/wl-color-picker.sh;
      #  sha256 = "0f3i86q9vx0665h2wvmmnfccd85kav4d9kinfzdnqpnh96iqsjkg";
      #};
      #".config/sway/screenshot.sh".source = ./screenshot.sh;
      #".config/sway/ocr.sh".source = ./ocr.sh;
      #".config/sway/copy-date.sh".source = ./copy-date.sh;
      #".config/sway/lock.sh".source = ./lock.sh;
    };
  };
  wayland.windowManager.sway = {
    enable = true;
    config = {
      gaps = {
        smartBorders = "on";
        smartGaps = true;
      };
      floating.border = 1;
      window.border = 1;
      bars = [
        {
          position = "top";
          colors.background = "#00000096";
          fonts = {
            names = [
              "JetBrainsMono NF"
              "Font Awesome 6 Free"
            ];
          };
          statusCommand = "${pkgs.i3status-rust}/bin/i3status-rs /home/twostone/.config/i3status-rust/config-default.toml";
        }
      ];
      fonts = {
        names = [ "Jetbrains Mono Nerd Font" ];
        style = "Regular Bold";
        size = 8.0;
      };
      input = {
        "*" = {
          xkb_layout = "de,us,ie";
          xkb_variant = "nodeadkeys,,";
          xkb_options = "grp:alt_shift_toggle";
          xkb_numlock = "enable";
        };
          #"1452:591:Keychron_K4_Keychron_K4" = {
          #xkb_layout = "us";
          #xkb_options = "caps:none";
          #};
      };
      menu = menu;
      modifier = modifier;
      left = left;
      down = down;
      up = up;
      right = right;
      keycodebindings = {
        "--release 133" = "exec ${menu}";
      };
      workspaceOutputAssign = [
        {
          workspace = "1";
          output = "DP-1";
        }
        {
          workspace = "2";
          output = "DP-1";
        }
        {
          workspace = "3";
          output = "DP-1";
        }
        {
          workspace = "4";
          output = "DP-1";
        }
        {
          workspace = "5";
          output = "DVI-D-1";
        }
        {
          workspace = "6";
          output = "DVI-D-1";
        }
        {
          workspace = "7";
          output = "DVI-D-1";
        }
        {
          workspace = "8";
          output = "HDMI-A-2";
        }
        {
          workspace = "9";
          output = "HDMI-A-2";
        }
        {
          workspace = "10";
          output = "HDMI-A-2";
        }
      ];
      keybindings = {
        "${modifier}+Shift+r" = "reload";
        # Kill focused window
        "${modifier}+c" = "kill";
        "${modifier}+Return" = "exec ghostty";
        "${modifier}+m" = "exec rofi -show ssh";
        "${modifier}+Shift+s" = "exec grim -g \"$(slurp)\" - | xclip -i -selection clipboard -t image/png";
        "${modifier}+Shift+c" =
          "exec grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png";
        "${modifier}+m+d" = "input * xkb_switch_layout 0";
        "${modifier}+m+u" = "input * xkb_switch_layout 1";
        "${modifier}+m+i" = "input * xkb_switch_layout 2";
        "${modifier}+Shift+y" = "exec ${pkgs.swaylock-effects}/bin/swaylock --screenshots --clock --indicator --indicator-radius 100 --indicator-thickness 7 --effect-blur 7x5 --effect-vignette 0.5:0.5 --ring-color bb00cc  --key-hl-color 880033 --line-color 00000000 --inside-color 00000088 --separator-color 00000000 --font 'JetBrains Nerdfont Mono' --grace 2 --fade-in 0.4 --daemonize";
        "${modifier}+Shift+e" = "exec powermenu";

        "${modifier}+Shift+n" = "exec variety -n";
        "${modifier}+Shift+p" = "exec variety -p";
        "${modifier}+Shift+f" = "exec variety -f";

          #bindsym $mod+Shift+i exec swaync-client -t -sw
        "${modifier}+Shift+i" = "exec swaync-client -t -sw";

        "XF86AudioRaiseVolume" = "exec 'pactl set-sink-volume @DEFAULT_SINK@ +1%'";
        "XF86AudioLowerVolume" = "exec 'pactl set-sink-volume @DEFAULT_SINK@ -1%'";
        "XF86AudioMute" = "exec 'pactl set-sink-mute @DEFAULT_SINK@ toggle'";
        "XF86AudioMicMute" = "exec 'pactl set-source-mute @DEFAULT_SOURCE toggle'";
        "XF86AudioPlay" = "exec ${pkgs.playerctl}/bin/playerctl play-pause";
        "XF86AudioPause" = "exec ${pkgs.playerctl}/bin/playerctl play-pause";
        "XF86AudioNext" = "exec ${pkgs.playerctl}/bin/playerctl next";
        "XF86AudioPrev" = "exec ${pkgs.playerctl}/bin/playerctl previous";
        "XF86AudioStop" = "exec ${pkgs.playerctl}/bin/playerctl stop";
        "XF86MyComputer" = "exec ${pkgs.nwg-displays}/bin/nwg-displays";
        "XF86HomePage" = "exec firefox";
        "XF86Calculator" = "exec speedcrunch";
        "XF86AudioMedia" = "exec spotify";

        ## Switch focus using hjkl
        "${modifier}+${left}" = "focus left";
        "${modifier}+${down}" = "focus down";
        "${modifier}+${up}" = "focus up";
        "${modifier}+${right}" = "focus right";

        ### With arrow keys
        "${modifier}+Left" = "focus left";
        "${modifier}+Down" = "focus down";
        "${modifier}+Up" = "focus up";
        "${modifier}+Right" = "focus right";

        ## Move the focused window with the same, but add Shift
        "${modifier}+Shift+${left}" = "move left";
        "${modifier}+Shift+${down}" = "move down";
        "${modifier}+Shift+${up}" = "move up";
        "${modifier}+Shift+${right}" = "move right";

        ### With arrow keys
        "${modifier}+Shift+Left" = "move left";
        "${modifier}+Shift+Down" = "move down";
        "${modifier}+Shift+Up" = "move up";
        "${modifier}+Shift+Right" = "move right";

        # Workspaces
        ## Switch to workspace
        "${modifier}+1" = "workspace number 1";
        "${modifier}+2" = "workspace number 2";
        "${modifier}+3" = "workspace number 3";
        "${modifier}+4" = "workspace number 4";
        "${modifier}+5" = "workspace number 5";
        "${modifier}+6" = "workspace number 6";
        "${modifier}+7" = "workspace number 7";
        "${modifier}+8" = "workspace number 8";
        "${modifier}+9" = "workspace number 9";
        "${modifier}+0" = "workspace number 10";

        ## Move focused container to workspace
        "${modifier}+Shift+1" = "move container to workspace number 1";
        "${modifier}+Shift+2" = "move container to workspace number 2";
        "${modifier}+Shift+3" = "move container to workspace number 3";
        "${modifier}+Shift+4" = "move container to workspace number 4";
        "${modifier}+Shift+5" = "move container to workspace number 5";
        "${modifier}+Shift+6" = "move container to workspace number 6";
        "${modifier}+Shift+7" = "move container to workspace number 7";
        "${modifier}+Shift+8" = "move container to workspace number 8";
        "${modifier}+Shift+9" = "move container to workspace number 9";
        "${modifier}+Shift+0" = "move container to workspace number 10";

        ## Move workspace to different output
        "${modifier}+greater" = "move workspace to output right";
        "${modifier}+less"    = "move workspace to output left";

        ## Workspaces can have any name you want, not just numbers.
        ## We just use 1-10 as the default.
        # Layout stuff
        ## You can "split" the current object of your focus with ${modifier}+b, ${modifier}+v for horizontal and vertical splits respectively.
        "${modifier}+b" = "splith";
        "${modifier}+v" = "splitv";

        ## Switch the current container between different layout styles
        "${modifier}+s" = "layout stacking";
        "${modifier}+w" = "layout tabbed";
        "${modifier}+e" = "layout toggle split";

        ## Make the current focus fullscreen
        "${modifier}+f" = "fullscreen";

        ## Toggle the current focus between tiling and floating mode
        "${modifier}+Shift+space" = "floating toggle";

        ## Swap focus between the tiling area and the floating area
        "${modifier}+space" = "focus mode_toggle";

        ## Move focus to the parent container
        "${modifier}+a" = "focus parent";

        # Scratchpad
        ## Sway has a "scratchpad", which is a bag of holding for windows. You can send windows there and get them back later.
        ## Move the currently focused window to the scratchpad
        "${modifier}+Shift+minus" = "move scratchpad";
        ## Show the next scratchpad window or hide the focused scratchpad window. If there are multiple scratchpad windows, this command cycles through them.
        "${modifier}+minus" = "scratchpad show";
        # Resizing containers
        # Mode "resize"
        "${modifier}+r" = "mode 'resize'";
      };
      modes = {
        resize = {
          # left will shrink the containers width
          # right will grow the containers width
          # up will shrink the containers height
          # down will grow the containers height
          "${left}" = "resize shrink width ${resizeAmount}";
          "${down}" = "resize grow height ${resizeAmount}";
          "${up}" = "resize shrink height ${resizeAmount}";
          "${right}" = "resize grow width ${resizeAmount}";
          ## With arrow keys
          "Left" = "resize shrink width ${resizeAmount}";
          "Down" = "resize grow height ${resizeAmount}";
          "Up" = "resize shrink height ${resizeAmount}";
          "Right" = "resize grow width ${resizeAmount}";
          # Return to default mode
          "Return" = "mode 'default'";
          "Escape" = "mode 'default'";
        };
      };
      startup = [
        # Notification daemon
        #{ command = "swaync"; }
        # Polkit
        { command = "/run/current-system/sw/libexec/polkit-gnome-authentication-agent-1"; }
        # wm name
        { command = "wmname LG3D"; }
        # BG switcher
        #{ command = "variety"; }
        # Java tiling wm fix
        { command = "export _JAVA_AWT_WM_NONREPARENTING=1"; }
        #wayneko (the cat)
        #{ command = "wayneko --layer overlay &"; }
      ];
      #terminal = flake.alacritty;  # TODO: Remove! Why is this here???
      window.titlebar = false;
      workspaceAutoBackAndForth = true;
      output = {
        "*" = {
          bg = "${background} fill #1d2021";
        };
        # You can get the names of your outputs by running: swaymsg -t get_outputs
        # Right monitor
        DVI-D-1 = {
          resolution = "1920x1080";
          position = "2970,0";
        };
        # Middle monitor
        DP-1 = {
          resolution = "1920x1080";
          position = "1050,0";
        };
        # Left monitor
        HDMI-A-2 = {
          resolution = "1680x1050";
          position = "0,0";
          transform = "90";
        };
      };
    };
    extraConfig = ''
        # Inhibit idle whenever any view is fullscreen
        for_window [class=".*"] inhibit_idle fullscreen
        for_window [app_id=".*"] inhibit_idle fullscreen
      '';
  };
  home.packages = with pkgs; [
    tesseract4
    waybar
    i3status-rust
    wmname
    slurp
    grim
    swappy
    swaylock-effects
    notify-desktop
    mako
    swaynotificationcenter
    libappindicator
    swaybg
    nwg-displays
    waytrogen
    #wayneko
    #glpaper
  ];
}
