#!/bin/sh
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Amphetamine on/off button (like waybar's idle_inhibitor).
# The widget's onClick is a no-op; StableBar then re-runs this script with
# SENDER=action, so a click toggles AND reports in a single osascript call.
# Hidden when Amphetamine isn't running, so it never gets launched by accident.
pgrep -x Amphetamine >/dev/null || { echo '{"text":"","hidden":true}'; exit 0; }

if [ "$SENDER" = "action" ]; then
  script='tell application "Amphetamine"
    if session is active then
      end session
    else
      start new session
    end if
    return session is active
  end tell'
else
  script='tell application "Amphetamine" to return session is active'
fi

if [ "$(osascript -e "$script" 2>/dev/null)" = "true" ]; then
  echo '{"text":"","state":"active"}'
else
  echo '{"text":""}'
fi
