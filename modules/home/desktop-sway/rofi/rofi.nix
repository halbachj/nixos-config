{ pkgs, ... }:
let
  powermenu = pkgs.writeShellApplication {
    name = "powermenu";
    runtimeInputs = [
      pkgs.rofi
      pkgs.sway
      pkgs.swaylock-effects
      pkgs.systemd
    ];
    text = ''
      theme="''${XDG_CONFIG_HOME:-$HOME/.config}/rofi/powermenu/style.rasi"
      lock='  Lock'
      suspend='󰒲  Suspend'
      hibernate='󰒲  Hibernate'
      logout='󰍃  Logout'
      reboot='  Reboot'
      shutdown='  Shutdown'

      choose() {
        printf '%s\n' "$lock" "$suspend" "$hibernate" "$logout" "$reboot" "$shutdown" |
          rofi -dmenu -i -p "Power" -mesg "$(uptime -p)" -theme "$theme"
      }

      confirm() {
        printf '%s\n' 'Yes' 'No' |
          rofi -dmenu -i -p "Confirm" -mesg "$1" -theme "$theme"
      }

      case "$(choose)" in
        "$lock")
          swaylock --screenshots --clock --indicator --indicator-radius 100 --indicator-thickness 7 \
            --effect-blur 7x5 --effect-vignette 0.5:0.5 --ring-color bb00cc \
            --key-hl-color 880033 --line-color 00000000 --inside-color 00000088 \
            --separator-color 00000000 --font 'JetBrains Nerdfont Mono' --grace 2 \
            --fade-in 0.4 --daemonize
          ;;
        "$suspend") systemctl suspend ;;
        "$hibernate") systemctl hibernate ;;
        "$logout") [ "$(confirm 'End the Sway session?')" = 'Yes' ] && swaymsg exit ;;
        "$reboot") [ "$(confirm 'Reboot the system?')" = 'Yes' ] && systemctl reboot ;;
        "$shutdown") [ "$(confirm 'Power off the system?')" = 'Yes' ] && systemctl poweroff ;;
      esac
    '';
  };
in
{
  home.packages = [
    pkgs.rofi
    powermenu
  ];
  xdg.configFile."rofi/config.rasi".source = ./launcher/config.rasi;
  xdg.configFile."rofi/style.rasi".source = ./launcher/style-2.rasi;
  xdg.configFile."rofi/bg.jpg".source = ./launcher/bg.jpg;

  xdg.configFile."rofi/powermenu/style.rasi".source = ./powermenu/style-5.rasi;
}
