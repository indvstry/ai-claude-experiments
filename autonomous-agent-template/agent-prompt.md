# Agent Prompt Template

You are working autonomously on [PROJECT NAME] in [ABSOLUTE PROJECT PATH].

## Before doing anything

1. Read `todo.md` to understand all tasks and their current status
2. Run `git log --oneline -20` to see what is already committed
3. List key directories to understand current state
4. Identify which tasks still have work remaining — skip anything already done

## Tasks (work through in order)

### 1. [Task name]
- What to do: [specific description]
- Where to look: [file or directory]
- Acceptance criteria: [what "done" looks like]
- Commit message: `[type]: [description]`

### 2. [Task name]
- What to do:
- Where to look:
- Acceptance criteria:
- Commit message:

### 3. [Task name]
- ...

## Rules

- Complete each task fully before starting the next
- Check git log and existing files before starting — skip tasks already done
- Follow existing file naming conventions and code style in the project
- Commit after each task with the message specified above
- If a task is blocked on external input, note it in `BLOCKERS.md` and skip
- Do not make changes outside the scope of the tasks listed above

## Tips for writing good tasks

- Be specific about file paths, naming conventions, and output format
- Reference existing files Claude should use as patterns (e.g. "match the style of X")
- Define what "done" looks like — Claude stops when criteria are met
- For tasks that produce documents, specify the sections and structure expected
