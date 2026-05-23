---
name: skill-creator
domain: meta
title: Skill Creator
trigger_tags: [create skill, new skill, write a skill, skill template]
sources: []
scripts: []
resources:
  - path: resources/skill_template.md
    description: Canonical skill bundle template with frontmatter and bundle layout convention
created_at: 2026-05-23T22:30:00Z
updated_at: 2026-05-23T22:30:00Z
---

### Skill Creator

**Description:** Creates new agent skills from a template, generating the standard bundle structure and filling in metadata.

**Trigger Logic:** Use when the user asks to create a new skill, or when an existing skill bundle needs to be generated from scratch. This is the entry point for all skill authoring.

#### Interface

- **Input:** `skill_name` (`String`) — filename-friendly slug for the skill (e.g. `code-review`)
- **Input:** `domain` (`String`) — primary domain category
- **Input:** `description` (`MarkdownText`) — one-sentence summary of what the skill does
- **Input:** `instructions` (`MarkdownText`) — step-by-step procedure the agent follows when executing this skill
- **Output:** `skill_path` (`Path`) — path to the created `SKILL.md` under `agents/skills/<name>/`

#### Usage Guidelines

- **Do:** Create an `agents/skills/<skill-name>/SKILL.md` with complete frontmatter.
- **Do:** Include `trigger_tags` that match natural language cues users would say.
- **Do:** Populate `sources` with provenance if adapting from knowledge pages.
- **Don't:** Add empty `scripts/`, `resources/`, or `tests/` subdirectories — create them only when they have content.
- **Don't:** Leave frontmatter fields blank — empty values defeat indexability.

#### Examples

```markdown
---
name: code-review
domain: engineering
title: Code Review
trigger_tags: [review code, code review, audit code]
---

### Code Review

**Description:** Reviews code changes for correctness, style, and security.
...
```

#### Sources

- `resources/skill_template.md` — bundled template this skill uses
