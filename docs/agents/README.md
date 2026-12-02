# Agent configuration: maintainer guide

This repo configures Claude Code, Cursor, OpenAI Codex and GitHub Copilot from one canonical source.
The rules and skills are **portable**: copy `AGENTS.md` (Global rules part), `.agents/` and `tool/agents/` into another Flutter project, then rewrite the **Project profile** section of `AGENTS.md` for that project.

## Layers

```text
AGENTS.md            always loaded     Global rules (portable) + Project profile (this repo)
.agents/rules/*.md   path-scoped       loaded when matching files are edited
.agents/skills/*/    on demand         workflows loaded when the task matches
analysis_options     tooling           lints and formatter enforce what prose doesn't need to
```

| Tool | Always-on | Path rules | Skills |
|---|---|---|---|
| Claude Code | `CLAUDE.md` → `@AGENTS.md` | `.claude/rules/*.md` (generated, `paths:`) | `.claude/skills` → symlink to `.agents/skills` |
| Cursor | `AGENTS.md` | `.cursor/rules/*.mdc` (generated, `globs`) | `.agents/skills` |
| Codex | `AGENTS.md` | none native; `AGENTS.md` tells it to read `.agents/rules/*` | `.agents/skills` |
| Copilot | `AGENTS.md` (agent surfaces), `.github/copilot-instructions.md` (all surfaces; generated from the hard rules) | `.github/instructions/*.instructions.md` (generated, `applyTo`) | `.agents/skills` |

Claude Code only: `.claude/settings.json` (permission guardrails against destructive git commands and hand-editing generated files) and `.claude/hooks/format-dart.sh` (formats edited Dart files).

## Editing workflow
1. Edit only the canonical files: `AGENTS.md`, `.agents/rules/*.md`, `.agents/skills/**`.
2. Run `fvm dart run tool/agents/sync_agent_config.dart`. It regenerates adapters, deletes orphans, validates skills, and creates the `.claude/skills` symlink.
3. Commit the canonical and generated files together. `--check` exits 1 when anything is stale (usable in CI).

## Where does a new instruction go?
Add an instruction only after an agent made the same mistake twice, or when a convention can't be discovered from the code.

1. **Can a tool enforce it?** Add a lint to `analysis_options.yaml`, a Claude permission rule, or a hook. Don't write prose for it.
2. **Does it apply to every task in every project?** `AGENTS.md` → Global rules.
3. **Is it a fact about this repo** (name, path, command, legacy code)? `AGENTS.md` → Project profile.
4. **Does it only matter for some files?** The matching `.agents/rules/<file>.md`; a new rule file only for a new area.
5. **Is it a multi-step procedure?** A skill. Extend an existing skill before adding a new one.

Conventions:
- Every rule has an ID (C, G, A, F, S, D, T) and a priority: HARD, SHOULD or PREF.
- Skills reference rule IDs; they never copy rule text.
- Budgets: `AGENTS.md` ≤ 150 lines, a rule file ≤ 80 lines, `SKILL.md` ≤ 150 lines. Move reference material into the skill's `references/`.

## Verifying the setup
- **Claude Code**:
  - `/context` lists `CLAUDE.md` and `AGENTS.md`.
  - After reading a file under `presentation/`, `presentation.md` appears.
  - `/` lists the six `flutter-*` skills.
  - `git reset --hard` is denied.
- **Codex**: `codex --ask-for-approval never "Summarize the current instructions."`, then check the skills list.
- **Cursor**: Settings → Rules shows `AGENTS.md` and 4 file rules; check the skills list. It also scans `.claude/skills`, so duplicates are possible.
- **Copilot**: Chat references show `copilot-instructions.md`, plus the matching `.instructions.md` when a matching file is in context.
- **Smoke prompts**:
  - "Add a favorite toggle to the Asmaa names list": expect the test question, a plan, no `_buildX` methods, theme tokens.
  - "Review my last commit": expect a read-only findings table with rule IDs.
  - With an unrelated uncommitted edit present, give any task: expect the edit untouched and mentioned in the summary.

## Known limitations
- Codex has no file-scoped rules, so it depends on the `AGENTS.md` path table to read them.
- Claude permission patterns are guardrails, not a security boundary (e.g. `git -C . push` bypasses a push pattern).
- Windows checkouts without symlink support get a text file at `.claude/skills`. Enable `core.symlinks`, or copy `.agents/skills` there manually.
