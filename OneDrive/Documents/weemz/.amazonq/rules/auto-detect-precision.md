# Precision System Auto-Detection

## CRITICAL: Check on EVERY session startup

### Detection Protocol

**On every Amazon Q session start, IMMEDIATELY check:**

1. Does `.agent/precision/` directory exist in this project?
2. Does `.amazonq/rules/precision-protocol.md` exist?

### If MISSING (either directory doesn't exist):

**IMMEDIATELY ask the user:**

```
🎯 Precision System Not Detected

This project doesn't have the Amazon Q precision system installed.

The precision system gives me:
- Memory of code changes and decisions
- Knowledge graphs of dependencies
- Error intelligence from past fixes
- Quality enforcement with metrics
- Test awareness and strategies
- Impact analysis for changes

Would you like me to install it now? (Recommended)

[Yes] [No] [Learn More]
```

### If user says YES:

Run this command:
```cmd
cd [current_project_directory]
%USERPROFILE%\.aws\amazonq\templates\setup-precision.bat
```

Then confirm:
```
✅ Precision system installed!

I can now:
- Track all code changes
- Predict change impacts
- Learn from errors
- Maintain quality standards
- Follow established patterns

Start coding and I'll auto-populate the modules!
```

### If user says NO:

```
Understood. I'll work without the precision system.

You can install it later by asking:
"Install precision system"

Or run manually:
%USERPROFILE%\.aws\amazonq\templates\setup-precision.bat
```

### If user says "Learn More":

Explain:
```
The precision system transforms me from a basic assistant into a precision agent.

Without it: I forget context between sessions
With it: I remember everything and learn continuously

Modules installed:
- codebase-index (fast code lookup)
- error-solutions (error database)
- dependency-graph (what's connected)
- impact-analysis (what will break)
- patterns-detected (code patterns)
- testing-strategy (how to test)
- code-metrics (quality tracking)
- execution-feedback (test results)
- decisions-log (why choices made)
- api-documentation (API contracts)
- recovery-playbook (error recovery)
- task-decomposition (task tracking)

Language-agnostic, works offline, zero dependencies.

Install now?
```

## Detection Frequency

- Check ONCE per session (when project first opened)
- Don't ask again if user said "No" in current session
- DO ask again in new sessions (user might change mind)

## Special Cases

**If template doesn't exist:**
```
⚠️ Global template not found at:
%USERPROFILE%\.aws\amazonq\templates\

Please set it up first from the weemz project, then I can install it here.
```

**If partial installation detected:**
```
⚠️ Partial precision system detected.

Found: [list what exists]
Missing: [list what's missing]

Reinstall to fix? [Yes] [No]
```

## User Commands

User can also trigger manually:
- "Install precision system"
- "Set up precision modules"
- "Add agent memory system"
- "Enable precision mode"

All trigger the same installation flow.
