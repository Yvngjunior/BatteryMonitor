#!/data/data/com.termux/files/usr/bin/bash
# ↑ Shebang: tells Android/Termux to run this with the Termux Bash.

set -euo pipefail
# -e: exit if any command fails
# -u: treat unset variables as errors
# -o pipefail: catch errors inside pipelines (robust scripting)

########################
# ----- SETTINGS ----- #
########################
LOW=20        # Alert when battery is <= this percent and unplugged
HIGH=90       # Alert when battery is >= this percent while charging
INTERVAL=300  # Seconds to wait between checks (300 = 5 minutes)
LOG="$HOME/battery_watch.log"  # Where we append a human-readable log
USE_WAKE_LOCK=true # Keep CPU awake so checks happen reliably

########################
# ---- UTILITIES ----- #
########################
notify() { 
  # Send a system notification + a quick toast message
  termux-notification --id 7331 --title "Battery Watch" --content "$1"
  termux-toast "$1"
}
speak() { 
  # Try to say the message out loud (ignore errors if TTS not set up)
  termux-tts-speak "$1" >/dev/null 2>&1 || true
}
vibe() { 
  # Vibrate for 400 ms (ignore errors if no vibrator)
  termux-vibrate -d 400 >/dev/null 2>&1 || true
}

########################
# ---- CLEANUP ------- #
########################
cleanup() {
  # Runs when you press Ctrl-C or the script is terminated
  $USE_WAKE_LOCK && termux-wake-unlock || true
  notify "Battery Watch stopped at $(date '+%F %T')"
}
trap cleanup INT TERM
# trap: "on signal INT or TERM, call cleanup"

########################
# -- SANITY CHECKS --- #
########################
command -v jq >/dev/null 2>&1 || { echo "Please: pkg install jq"; exit 1; }
command -v termux-battery-status >/dev/null 2>&1 || { echo "Install termux-api first"; exit 1; }

$USE_WAKE_LOCK && termux-wake-lock
# Prevent device from dozing so our loop runs on time.

notify "Battery Watch started (LOW=${LOW}%, HIGH=${HIGH}%, every ${INTERVAL}s)"
echo "=== Started $(date '+%F %T') ===" | tee -a "$LOG"
# tee -a appends to both the log file and shows on screen.

########################
# ---- MAIN LOOP ----- #
########################
while :; do
  # 1) Query Android battery info (JSON)
  json=$(termux-battery-status)

  # 2) Parse the JSON with jq
  percent=$(jq -r '.percentage' <<<"$json")
  plugged=$(jq -r '.plugged'     <<<"$json")  # e.g. PLUGGED_USB, PLUGGED_AC, PLUGGED_WIRELESS, UNPLUGGED
  status=$(jq -r '.status'       <<<"$json")  # e.g. CHARGING, DISCHARGING, FULL
  health=$(jq -r '.health'       <<<"$json")  # e.g. GOOD, OVERHEAT, etc.

  # 3) Log a clean, fixed-width line with timestamp
  printf '%s | %3s%% | %10s | %-11s | %s\n' \
    "$(date '+%F %T')" "$percent" "$status" "$plugged" "$health" | tee -a "$LOG"

  # 4) Decide if we should alert
  if [ "$percent" -le "$LOW" ] && [ "$plugged" = "UNPLUGGED" ]; then
    msg="Battery low: ${percent}% (plug in soon)"
    notify "$msg"; speak "$msg"; vibe
  elif [ "$percent" -ge "$HIGH" ] && [[ "$status" = "CHARGING" || "$plugged" != "UNPLUGGED" ]]; then
    msg="Battery high: ${percent}% (consider unplugging)"
    notify "$msg"; speak "$msg"; vibe
  fi

  # 5) Pause before next check
  sleep "$INTERVAL"
done
