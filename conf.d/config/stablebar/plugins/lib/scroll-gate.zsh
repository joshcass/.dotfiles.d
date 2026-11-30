# Shared scroll gating for scroll-to-adjust widgets (sourced by volume.sh, brightness.sh).
#
# StableBar runs one action per scroll event, and a single trackpad swipe (with
# macOS acceleration + momentum) sends ~50-100 events over ~1s. scroll_gate decides
# whether this event should step, by how far you actually scrolled:
#   - the first event of a gesture (after GAP_MS of quiet) steps once
#   - after that, one more step per DISTANCE of accumulated |SCROLL_DELTA|
# From logged swipes: small ones total ~150-400, big ones ~700-900.
# Usage: scroll_gate NAME || exit 0      (keep everything before it cheap)
GAP_MS=${GAP_MS:-250}
DISTANCE=${DISTANCE:-400}
DEBUG=${DEBUG:-0}                     # 1 = log every event to $TMPDIR/stablebar-NAME.log

zmodload zsh/datetime
scroll_gate() {
  local state="${TMPDIR:-/tmp}/stablebar-$1.state" t=$EPOCHREALTIME
  local now=$(( ${t%.*} * 1000 + 10#${${t#*.}[1,3]} )) last=0 acc=0 why d
  [[ -f $state ]] && read -r last acc < "$state"
  d=${SCROLL_DELTA:-1}; d=${d#-}; d=${d%.*}; (( d < 1 )) && d=1
  if (( now - last >= GAP_MS )); then acc=0 why=gesture
  else
    acc=$(( acc + d ))
    if (( acc >= DISTANCE )); then acc=$(( acc - DISTANCE )) why=distance; else why=skip; fi
  fi
  print -r -- "$now $acc" > "$state"
  (( DEBUG )) && print -r -- "$now delta=$SCROLL_DELTA acc=$acc $why" >> "${TMPDIR:-/tmp}/stablebar-$1.log"
  [[ $why != skip ]]
}
