# Design skills + orchestrator subagent

75 agent skills from 5 upstream repos are installed **project-scoped for
Claude Code** under `.claude/skills/`, pinned per-skill (source repo +
commit) in `skills-lock.json`. A single subagent —
[`.claude/agents/design-system-orchestrator.md`](../.claude/agents/design-system-orchestrator.md) —
routes between them under one precedence order so overlapping packs
(official Android skills, two Material 3 packs, a Compose styling pack,
and a 26-skill UX/UI framework) don't contradict each other.

This setup is deliberately **separate from REA** (the `rea/` submodule,
`bin/rea`, `REA.md`): no shared hooks, no shared setup, and the design
subagent is forbidden from invoking REA (and vice versa). See §4 of the
subagent file.

## 1. What was installed

Installed 2026-12-30 with, per repo:

```bash
npx skills add <repo> --skill '*' --agent claude-code --project --yes
```

| Repo | Skills | Pinned commit | Role (§3 of subagent) |
|---|---|---|---|
| [`android/skills`](https://github.com/android/skills) (Google, official) | 46 | `c3391a1fd074` | Platform truth: edge-to-edge, adaptive, Navigation 3, security, perf, testing… |
| [`hamen/material-3-skill`](https://github.com/hamen/material-3-skill) | 1 (`material-3`) | `14385f2bf380` | MD3 spec: tokens, 30+ components, dynamic color |
| [`allexp1/android-design`](https://github.com/allexp1/android-design) | 1 (`android-design`) | `e479db911d35` | Design judgement: expressive vs restrained, Google quality, iOS/web→Android |
| [`NI3singh/android-compose-design-skill`](https://github.com/NI3singh/android-compose-design-skill) | 1 (`android-compose-design`) | `9a9f6c4f7aff` | Creative layer: escape generic Compose look, within MD3 |
| [`plugin87/ux-ui-agent-skills`](https://github.com/plugin87/ux-ui-agent-skills) | 26 | `615d3196cb8d` | Process/QA doctrine: token-by-intent, 8 states, honest verification, UX writing |

Full per-skill names are indexed in §1 of the subagent file; the exact
pins live in `skills-lock.json`. There are no name collisions (every
`.claude/skills/<name>/` matches its frontmatter `name`); all conflicts
between packs are semantic and are resolved in §4 of the subagent file
(Roboto vs custom font, dynamic color vs brand palette, the two
different things called `performance`, web gates vs Compose, …).

> ⚠️ The `skills` CLI security audit was **skipped** during install
> (GitHub rate-limit: "GitHub did not confirm it is public"). Installed ≠
> audited — review a pack before trusting it with more than reading.

## 2. Using the subagent

The subagent is a Claude Code subagent (`.claude/agents/`). Delegate
Android design work to it explicitly, e.g.:

```text
Use the design-system-orchestrator subagent: design the recipe detail
screen in Jetpack Compose with Material 3, phone + tablet.
Use the design-system-orchestrator subagent: critique this settings
screen against Google's quality guidelines.
```

It will: detect the actual stack/form factor in the repo first (this
repo currently has **no Android app** — no Gradle/Manifest files outside
`.claude/` — so a greenfield ask needs its stack assumption recorded),
load at most 3 skills per stage, and apply the precedence order
(user/project conventions → a11y/platform → official `android/skills` →
`android-design` judgement → `material-3` spec → plugin87 process →
`android-compose-design` creativity).

Other agents (Cursor, Codex, …) don't read `.claude/agents/`; for them,
install the same packs with `--agent <that-agent>` (see §3) and use the
subagent file as the routing prompt manually.

## 3. Maintenance

```bash
npx skills list     # what's installed, from where
npx skills check    # upstream updates / local drift, without installing
npx skills update   # bump pins in skills-lock.json
```

- Never hand-edit files under `.claude/skills/` — they are lock-pinned
  upstream copies; edits drift and are overwritten on update. Change
  routing behaviour in `.claude/agents/design-system-orchestrator.md`.
- To add another agent target later, re-run the §1 command with that
  `--agent` value; the Claude Code copies do not appear there automatically.
- Remove a skill: `npx skills remove <name> --yes`.

## 4. Known limit: plugin87 is guidance-only here

The `skills` CLI copied only each plugin87 skill's `SKILL.md` — not its
gate scripts, tokens, or 2,144-design-system library. Those skills know
this and mandate a "guidance-only mode" banner + a
`Skipped (kit not installed):` line instead of fake gate numbers; the
orchestrator enforces exactly that (subagent §6) and translates its web
gates to Android equivalents (window-size-class previews, TalkBack/
semantics, ≥48dp targets, project build/lint/tests).

Installing the full kit (`npx ux-ui-agent-skills@3.1.1 init` or the
Claude Code plugin) is **not** done here on purpose: it writes
`AGENTS.md`/`CLAUDE.md`/hooks at the repo root, which would collide with
this project's own docs and the REA separation. It's your call to make
explicitly — the subagent will present the command, never run it.
