# Agent Memory System - Weemz Project

This directory contains the domain memory that enables long-running agent work on the weemz VSCode fork.

## Files

- **features.json**: Feature backlog with pass/fail status across all domains
- **progress.md**: Chronological log of all agent sessions
- **state.json**: Current system state snapshot
- **templates/**: Feature templates for each domain

## How It Works

### Two-Agent Pattern

1. **Initializer (Rules)**: `.amazonq/rules/agent-memory-protocol.md` sets the protocol
2. **Worker (Q)**: Reads memory → works on one feature → updates memory → commits

### Usage Examples

**Add a feature:**
```
"Add a feature to improve build performance"
"Add a research task to investigate electron alternatives"
```

**Work on features:**
```
"Work on the next high priority feature"
"Continue from last session"
"Fix the failing build tests"
```

**Check status:**
```
"What's the current state?"
"Show me all failing features"
"What did we work on last session?"
```

## Domains

- **code**: Implementation, bugs, refactoring, patches
- **research**: Investigations, experiments, analysis
- **ops**: Build system, CI/CD, deployment
- **docs**: Documentation, guides, READMEs
- **design**: Architecture, planning, technical decisions

## Weemz-Specific Context

This is a VSCode fork with:
- Custom branding and patches
- Shell-based build system
- Multi-platform support
- Extension compatibility modifications

The agent memory system helps track features, bugs, and improvements across all these areas.
