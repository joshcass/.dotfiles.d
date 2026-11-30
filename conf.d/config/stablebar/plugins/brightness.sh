#!/bin/zsh
# Scroll-to-adjust built-in display brightness for the brightness widget.
#   brightness.sh up|down   change brightness by STEP percent
STEP=5
source "${0:A:h}/lib/scroll-gate.zsh"
scroll_gate brightness || exit 0

case "$1" in
  up)   exec "${0:A:h}/brightness.py" "+$(( STEP / 100.0 ))" ;;
  down) exec "${0:A:h}/brightness.py" "-$(( STEP / 100.0 ))" ;;
  *)    exit 1 ;;
esac
