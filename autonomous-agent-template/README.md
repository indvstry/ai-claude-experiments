# Autonomous Claude Agent Template

Run a Claude agent unattended to work through a task list, with automatic hourly retry if quota is exhausted.

## How it works

1. You write `agent-prompt.md` describing what to do
2. `run-agent.sh` runs `claude --print --dangerously-skip-permissions` non-interactively
3. If quota is hit, cron retries every hour until it resets
4. When all tasks are done, the script removes itself from crontab and creates `.agent-done`

## Setup

### 1. Copy files to your project

```bash
cp run-agent.sh /path/to/your/project/
cp agent-prompt.md /path/to/your/project/
chmod +x /path/to/your/project/run-agent.sh
```

### 2. Edit `run-agent.sh`

Change the `PROJ` variable at the top to your project's absolute path.

### 3. Write your `agent-prompt.md`

Use the template provided. Key things to include:
- Tell Claude to check `git log` first so it knows what's already done
- List tasks in priority order with specific acceptance criteria
- Specify commit message format per task

### 4. Add to `.gitignore`

```
.agent-run.log
.agent-done
.agent-lock
```

### 5. Install the cron job (hourly retry)

```bash
PROJ="/path/to/your/project"
(crontab -l 2>/dev/null; echo "0 * * * * $PROJ/run-agent.sh >> $PROJ/.agent-run.log 2>&1") | crontab -
```

### 6. Start

```bash
nohup caffeinate -i /path/to/your/project/run-agent.sh &
```

- `nohup` — keeps running if you close the terminal tab
- `caffeinate -i` — prevents Mac from sleeping mid-task

## Monitor progress

```bash
tail -f /path/to/your/project/.agent-run.log
```

## Reset and re-run

```bash
rm /path/to/your/project/.agent-done
nohup caffeinate -i /path/to/your/project/run-agent.sh &
```

## Requirements

- Claude Code CLI installed at `/opt/homebrew/bin/claude`
- macOS (uses `stat -f %m` for lock age; Linux needs `stat -c %Y`)
- Git repo (agent commits after each task)

## Trade-offs vs alternatives

| | This approach | `/schedule` skill |
|---|---|---|
| Machine needs to stay on | Yes | No (runs on Anthropic servers) |
| File contents leave machine | No | Yes (sent to Anthropic) |
| Works with local files | Yes | Only via GitHub |
| Best for | Client/private projects | Personal projects on GitHub |
