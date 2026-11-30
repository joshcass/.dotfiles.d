#!/bin/zsh
# Scroll-to-adjust volume for the sound widget (like waybar's pulseaudio scroll).
#   volume.sh up|down   change output volume by STEP percent (unmutes on change)
STEP=5
source "${0:A:h}/lib/scroll-gate.zsh"
scroll_gate volume || exit 0

case "$1" in
  up)   op="+" ;;
  down) op="-" ;;
  *)    exit 1 ;;
esac
osascript -e "set v to (output volume of (get volume settings)) $op $STEP" \
          -e "if v > 100 then set v to 100" -e "if v < 0 then set v to 0" \
          -e "set volume output volume v without output muted"
