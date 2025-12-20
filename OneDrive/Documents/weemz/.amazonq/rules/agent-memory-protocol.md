# Agent Memory Protocol

## Bootup Ritual (ALWAYS DO THIS FIRST)

Before any work:
1. Read `.agent/features.json` - check feature status and priorities
2. Read `.agent/progress.md` - understand what happened last session
3. Read `.agent/state.json` - know current system state
4. Read recent git log - see actual changes made

## Work Protocol

- Pick ONE item from features.json with status "todo" or "failing"
- Work on it atomically - implement, test, verify
- If tests pass: mark "passing" in features.json
- If tests fail: mark "failing" with reason
- If blocked: mark "blocked" with blocker description

## Cleanup Ritual (ALWAYS DO THIS LAST)

After completing work:
1. Run relevant tests to verify state
2. Update feature status in `.agent/features.json`
3. Append session summary to `.agent/progress.md` with timestamp
4. Update `.agent/state.json` if system state changed
5. Commit changes with clear message referencing feature ID

## Memory Structure

- **features.json**: Source of truth for what needs to be done
- **progress.md**: Chronological log of all sessions
- **state.json**: Current system state (passing tests, known issues, environment)
- **Git history**: Actual implementation history

## Discipline

- Never work on multiple features simultaneously
- Never skip reading memory files
- Never skip updating memory after work
- Tests are the source of truth for "done"
- Leave codebase in clean, passing state
