# Agentic Workflows

Personal collection of scripts, workflows, and skills for agentic development.

## Repo structure

```
_agents/       Skills, workflows, and agent configuration
  skills/      Reusable skill instructions (markdown), one per subdirectory
  workflows/   Pipeline definitions chaining skills together (markdown)
scripts/       Shell scripts for dev tooling and automation
```

- **Skills** — self-contained markdown instructions for a specific task. An agent loads the skill, follows the steps, produces a result. Convention: `_agents/skills/<skill-name>/SKILL.md`.
- **Workflows** — markdown that sequences skills in a DAG/pipeline, passing output between steps. The agent reads the workflow and executes each referenced skill in order.

## Quick reference

- `scripts/devterm.zsh` — open a tmux session with 4 panes in the current dir
- `scripts/schedule.zsh` — schedule skills/workflows via cron (add, remove, list, run)

  Examples:
  ```
  scripts/schedule.zsh add _agents/skills/skill-creator "0 9 * * 1"
  scripts/schedule.zsh add workflow _agents/workflows/stock-pre-open "30 8 * * 1-5"
  scripts/schedule.zsh list
  scripts/schedule.zsh remove _agents/skills/skill-creator
  scripts/schedule.zsh run _agents/skills/skill-creator
  ```

## Coding Guidelines

Behavioral guidelines to reduce common LLM coding mistakes and LLM coding pitfalls.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.
