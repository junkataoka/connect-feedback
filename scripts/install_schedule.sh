#!/usr/bin/env bash
# install_schedule.sh — launchd job that runs connect_draft.sh ~3 weeks before
# each Connect deadline (default: May 1 and Nov 20, 09:00). launchd runs a
# missed job on wake. Wrapped in the LLM wiki heartbeat so a failure surfaces
# in the wiki sessionStart context and weekly report.
#
# Usage: scripts/install_schedule.sh [--install|--uninstall|--status]   (default --status)
# Env:   CONNECT_DATES="5-1 11-20" (month-day pairs), CONNECT_HOUR=9

set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
WIKI="${LLM_WIKI_ROOT:-$HOME/notes-md}"
HB="$WIKI/.scripts/wiki_heartbeat.sh"
LABEL="com.$(id -un).connect-draft"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG=/tmp/connect-draft.log
DATES="${CONNECT_DATES:-5-1 11-20}"
HOUR="${CONNECT_HOUR:-9}"

install() {
  cal=""
  for md in $DATES; do
    cal+="<dict><key>Month</key><integer>${md%-*}</integer><key>Day</key><integer>${md#*-}</integer><key>Hour</key><integer>$HOUR</integer><key>Minute</key><integer>0</integer></dict>"
  done
  cmd="date; $HB run connect-draft 4500 -- $REPO/scripts/connect_draft.sh"
  [ -x "$HB" ] || cmd="date; $REPO/scripts/connect_draft.sh"
  mkdir -p "$(dirname "$PLIST")"
  cat > "$PLIST" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>-lc</string><string>$cmd</string></array>
  <key>StartCalendarInterval</key><array>$cal</array>
  <key>EnvironmentVariables</key><dict><key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict></plist>
P
  plutil -lint -s "$PLIST" || exit 1
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
  launchctl bootstrap "gui/$(id -u)" "$PLIST" && echo "installed $LABEL ($DATES at $HOUR:00) → log $LOG"
}

case "${1:---status}" in
  --install) install ;;
  --uninstall) launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null; rm -f "$PLIST"; echo "removed $LABEL" ;;
  --status) launchctl list | grep -E "PID|$LABEL" || echo "$LABEL not installed"
            [ -f "$WIKI/.audit/heartbeat/connect-draft" ] && echo "last run: $(cat "$WIKI/.audit/heartbeat/connect-draft")"; true ;;
  *) echo "usage: $0 [--install|--uninstall|--status]" >&2; exit 2 ;;
esac
