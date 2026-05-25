#!/bin/bash
# Autonomous Claude agent runner — generic template
# 1. Copy this file to your project root
# 2. Set PROJ below to your project's absolute path
# 3. Write agent-prompt.md in the same directory
# 4. Run once manually: nohup caffeinate -i ./run-agent.sh &
# 5. Install cron for hourly retry on quota exhaustion:
#    echo "0 * * * * $PROJ/run-agent.sh >> $PROJ/.agent-run.log 2>&1" | crontab -

PROJ="/path/to/your/project"   # ← CHANGE THIS
CLAUDE="/opt/homebrew/bin/claude"
LOG="$PROJ/.agent-run.log"
DONE="$PROJ/.agent-done"
LOCK="$PROJ/.agent-lock"

cd "$PROJ" || exit 1

ts() { date '+%Y-%m-%d %H:%M:%S'; }

if [[ -f "$DONE" ]]; then
    echo "[$(ts)] Work complete. Delete .agent-done to re-run." >> "$LOG"
    exit 0
fi

# Prevent overlapping runs; treat locks older than 3h as stale
if [[ -f "$LOCK" ]]; then
    lock_age=$(( $(date +%s) - $(stat -f %m "$LOCK") ))
    if [[ $lock_age -lt 10800 ]]; then
        echo "[$(ts)] Already running (lock age ${lock_age}s). Skipping." >> "$LOG"
        exit 0
    fi
    echo "[$(ts)] Removing stale lock (age ${lock_age}s)." >> "$LOG"
    rm -f "$LOCK"
fi

touch "$LOCK"
trap 'rm -f "$LOCK"' EXIT

echo "[$(ts)] === Starting agent run ===" >> "$LOG"

OUTPUT=$("$CLAUDE" \
    --print \
    --dangerously-skip-permissions \
    --output-format text \
    "$(cat "$PROJ/agent-prompt.md")" 2>&1)

EXIT_CODE=$?
echo "$OUTPUT" >> "$LOG"
echo "[$(ts)] Exit code: $EXIT_CODE" >> "$LOG"

# Quota / rate-limit — retry next hour via cron
if echo "$OUTPUT" | grep -qiE \
    "rate.?limit|quota|usage.?limit|too.?many.?request|overloaded|credit|529|402"; then
    echo "[$(ts)] Quota hit — will retry in 1 hour." >> "$LOG"
    exit 1
fi

if [[ $EXIT_CODE -eq 0 ]]; then
    echo "[$(ts)] === Agent run complete ===" >> "$LOG"
    touch "$DONE"
    crontab -l 2>/dev/null | grep -v "run-agent.sh" | crontab -
    echo "[$(ts)] Removed from crontab." >> "$LOG"
    exit 0
fi

echo "[$(ts)] Non-quota error (exit $EXIT_CODE). Will retry next hour." >> "$LOG"
exit 1
