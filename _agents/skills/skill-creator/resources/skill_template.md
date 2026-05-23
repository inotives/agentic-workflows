---
# Manifest frontmatter (machine-parseable)
name: <skill-slug>                   # filename-friendly; matches the parent directory name
domain: <primary-tag>                # for indexing/organization within SKILL.md
title: <human-readable title>
trigger_tags: [<tag1>, <tag2>]       # tags that activate this skill at session start
sources:                              # provenance — docs this skill was compiled from
  - <path-to-source-doc>.md
scripts:                              # optional; populated only if scripts/ has files
  - path: scripts/<name>.py
    description: <what the script does>
    invoke: bash scripts/<name>.py --<arg> <value>
resources:                            # optional; populated only if resources/ has files
  - path: resources/<name>
    description: <what this resource is for>
created_at: <iso8601>
updated_at: <iso8601>
---

### <Skill Name>

**Description:** <Concise one-sentence summary of the skill's utility.>

**Trigger Logic:** <Contextual cues or conditions where this skill is optimal. Should answer: "when should I prefer this over similar skills?">

#### Interface

* **Input:** `<param_name>` (`<Type>`) — <description of what the agent provides>
* **Input:** `<param_name>` (`<Type>`) — <description>
* **Output:** `<return_name>` (`<Type>`) — <what the agent should expect back>

Types are explicit and parseable: `String`, `Integer`, `Boolean`, `JSON`, `JSON[]`, `Path`, `MarkdownText`, etc. For pure-instruction skills with no scripts, Interface still applies — describes conceptual inputs/outputs.

#### Usage Guidelines

* **Do:** <mandatory positive constraint>
* **Do:** <mandatory positive constraint>
* **Don't:** <mandatory negative constraint, with brief why>
* **Don't:** <mandatory negative constraint>

#### Examples

```<language>
<few-shot prompt or code snippet showing the skill in action>
```

#### Sources

- [<source-doc>](<path>) — <one-line note on what this source contributed>

---

## Bundle layout

A skill follows this shape under its own bundle directory:

```
agents/skills/<skill>/
├── SKILL.md                # manifest + instructions (required — this file)
├── scripts/                # optional: deterministic helpers run by the agent's host (e.g. Bash tool)
│   └── <name>.py
├── resources/              # optional: templates, data files, prompts
│   └── <name>
└── tests/                  # optional: validation tests for the scripts
    └── test_<name>.py
```

Most skills are manifest-only — the bundle structure exists so a skill can grow into scripts when a deterministic step (regex, parsing, lookup) outperforms asking the LLM to do it inline. Don't add empty `scripts/` / `resources/` / `tests/` directories until you have content for them.

## When copying this template

1. Decide the skill slug (e.g. `code-review`, `triage-bot`).
2. `mkdir -p agents/skills/<slug>/` and copy this `SKILL.md` into it.
3. Fill every placeholder — including frontmatter. Empty values defeat the index.
4. List the source docs in `sources` (load-bearing provenance).
5. Bump `updated_at` on every meaningful edit.
6. If adding scripts: include the `scripts:` manifest block, a working `invoke:` line, and a test under `tests/` for anything beyond a one-liner.
