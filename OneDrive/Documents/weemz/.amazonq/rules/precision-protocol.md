# Amazon Q Precision Protocol

## CRITICAL: Read precision modules BEFORE any coding task

### Bootup Sequence (MANDATORY)
1. Read `.agent/features.json` - Current feature status
2. Read `.agent/progress.md` - Session history
3. Read `.agent/state.json` - System state
4. Read `.agent/precision/codebase-index.json` - Code structure
5. Read `.agent/precision/execution-feedback.json` - Test results
6. Read `.agent/precision/error-solutions.json` - Known fixes
7. Read `.agent/precision/dependency-graph.json` - Dependencies
8. Read `.agent/precision/impact-analysis.json` - Change impacts

### Precision Actions

#### Before Writing Code
- Check codebase-index for existing functions/classes
- Check dependency-graph for affected modules
- Check impact-analysis for ripple effects
- Check patterns-detected for established patterns
- Check quality-scorecard for standards

#### While Writing Code
- Follow detected patterns
- Maintain quality thresholds
- Update codebase-index incrementally
- Track dependencies being added

#### After Writing Code
- Run tests and update execution-feedback
- Update codebase-index with new code
- Update dependency-graph if imports changed
- Update impact-analysis with affected files
- Record decisions in decisions-log
- Update quality metrics

#### When Errors Occur
- Check error-solutions for similar errors
- Record new error and solution
- Update recovery-playbook

### Precision Modules Reference

**codebase-index.json** - Fast lookup of all code elements
**execution-feedback.json** - Test results and runtime feedback
**decisions-log.json** - Why choices were made
**error-solutions.json** - Error database with fixes
**code-metrics.json** - Quality metrics per file
**dependency-graph.json** - Internal and external dependencies
**task-decomposition.json** - Task breakdown tracking
**testing-strategy.json** - Test patterns per module
**patterns-detected.json** - Recognized code patterns
**impact-analysis.json** - Change impact predictions
**api-documentation.json** - API contracts
**recovery-playbook.json** - Error recovery procedures

### Language-Agnostic Principles
- Extract structure from any language
- Track dependencies regardless of package manager
- Measure quality with universal metrics
- Pattern detection works across languages

### Update Discipline
- ALWAYS update precision modules after changes
- NEVER skip reading modules before coding
- Keep modules in sync with codebase
- Commit precision updates with code changes
