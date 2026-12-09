{ pkgs, ... }:
let
  lidHandler = pkgs.writeShellScript "macbook-lid-backlight" ''
    BL=/sys/class/backlight/intel_backlight
    KBD=/sys/class/leds/smc::kbd_backlight
    STATE_FILE=/proc/acpi/button/lid/LID0/state
    SAVE_BL=/run/saved-intel-backlight
    SAVE_KBD=/run/saved-kbd-backlight

    [ -r "$STATE_FILE" ] || exit 0

    if ${pkgs.gnugrep}/bin/grep -q closed "$STATE_FILE"; then
      if [ -d "$BL" ]; then
        cur=$(cat "$BL/brightness")
        [ "$cur" -gt 0 ] 2>/dev/null && echo "$cur" > "$SAVE_BL"
        echo 0 > "$BL/brightness"
        echo 4 > "$BL/bl_power" 2>/dev/null || true
      fi
      if [ -d "$KBD" ]; then
        cur_k=$(cat "$KBD/brightness")
        [ "$cur_k" -gt 0 ] 2>/dev/null && echo "$cur_k" > "$SAVE_KBD"
        echo 0 > "$KBD/brightness"
      fi
    else
      if [ -d "$BL" ]; then
        echo 0 > "$BL/bl_power" 2>/dev/null || true
        saved=$(cat "$SAVE_BL" 2>/dev/null || echo 1500)
        [ "$saved" -gt 0 ] 2>/dev/null || saved=1500
        echo "$saved" > "$BL/brightness"
      fi
      if [ -d "$KBD" ] && [ -f "$SAVE_KBD" ]; then
        cat "$SAVE_KBD" > "$KBD/brightness"
      fi
    fi
  '';
in
{
  # Turn screen and keyboard backlights off on lid close and restore on lid open
  services.acpid = {
    enable = true;
    lidEventCommands = "${lidHandler}";
  };

  # Apply backlight state at boot in case the laptop boots with the lid closed
  systemd.services.macbook-lid-backlight-init = {
    description = "Sync MacBook Air backlight with initial lid state";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lidHandler}";
    };
  };
}
