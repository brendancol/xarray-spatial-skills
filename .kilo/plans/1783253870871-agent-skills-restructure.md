# Agent Skills Restructure Plan

## Decisions (confirmed with user)
1. **Literal Agent Skills format** — each command becomes `skills/<name>/SKILL.md` per [agentskills.io/specification](https://agentskills.io/specification).
2. **Drop Cursor rules entirely** — `.cursor/rules/*.mdc`, `.cursorrules` removed.
3. **Single `.agent/` directory** — no per-tool output dirs (`.claude/commands`, `.codex/commands`, `.kilo/command` all consolidated).

## Target structure

```
.agent/
├── skills/
│   ├── backend-parity/SKILL.md
│   ├── bench/SKILL.md
│   ├── dask-notebook/SKILL.md
│   ├── deep-sweep/SKILL.md
│   ├── efficiency-audit/SKILL.md
│   ├── new-issues/SKILL.md
│   ├── ready-to-merge/SKILL.md
│   ├── release-major/SKILL.md
│   ├── release-minor/SKILL.md
│   ├── release-patch/SKILL.md
│   ├── review-contributor-pr/SKILL.md
│   ├── review-pr/SKILL.md
│   ├── rockout/SKILL.md
│   ├── sweep-accuracy/SKILL.md
│   ├── sweep-api-consistency/SKILL.md
│   ├── sweep-benchmarks/SKILL.md
│   ├── sweep-dependencies/SKILL.md
│   ├── sweep-documentation/SKILL.md
│   ├── sweep-error-handling/SKILL.md
│   ├── sweep-metadata/SKILL.md
│   ├── sweep-performance/SKILL.md
│   ├── sweep-reference-validation/SKILL.md
│   ├── sweep-security/SKILL.md
│   ├── sweep-style/SKILL.md
│   ├── sweep-test-coverage/SKILL.md
│   ├── sweeps-report/SKILL.md
│   ├── user-guide-notebook/SKILL.md
│   └── validate/SKILL.md
├── references/
│   ├── sweep-common.md      # shared contract (was _sweep-common.md, NOT a skill)
│   └── repo-context.md      # repo architecture/conventions (was .cursorrules)
└── state/                   # runtime — gitignored
```

## Conversion rules (per SKILL.md)

### Frontmatter
Each `.claude/commands/<name>.md` currently has **no** YAML frontmatter. Add:

```yaml
---
name: <name>           # from filename, must match parent dir
description: <...>     # from existing H1 line + first paragraph, ≤1024 chars
---
```

Full mapping of filename → `name` (all 28 are valid kebab-case, no renames needed):

| `name` | `description` source (H1) |
|---|---|
| `backend-parity` | Cross-Backend Consistency Audit |
| `bench` | Local Performance Comparison |
| `dask-notebook` | Dask ETL Notebook |
| `deep-sweep` | Run every sweep-* command focused on a single module |
| `efficiency-audit` | Compute Waste and Anti-Pattern Detection |
| `new-issues` | Feature Gap Analysis and Issue Creation |
| `ready-to-merge` | Surface PRs Safe to Merge |
| `release-major` | Release: Major |
| `release-minor` | Release: Minor |
| `release-patch` | Release: Patch |
| `review-contributor-pr` | Safety Prescreen for Untrusted Pull Requests |
| `review-pr` | Domain-Aware Pull Request Review |
| `rockout` | End-to-End Issue-to-Implementation Workflow |
| `sweep-accuracy` | Dispatch subagents to audit modules for numerical accuracy issues |
| `sweep-api-consistency` | Dispatch subagents to audit parameter naming and signature drift |
| `sweep-benchmarks` | Dispatch subagents to audit and extend asv benchmark coverage |
| `sweep-dependencies` | Audit packaging, optional-import, and dependency hygiene |
| `sweep-documentation` | Dispatch subagents to audit modules for documentation coverage and quality |
| `sweep-error-handling` | Dispatch subagents to audit input validation and error-message quality |
| `sweep-metadata` | Dispatch subagents to audit modules for metadata preservation |
| `sweep-performance` | Dispatch subagents to audit and fix performance issues |
| `sweep-reference-validation` | Dispatch subagents to validate algorithms against reference implementations |
| `sweep-security` | Dispatch subagents to audit modules for security vulnerabilities |
| `sweep-style` | Dispatch subagents to audit modules for PEP8 and coding-style issues |
| `sweep-test-coverage` | Dispatch subagents to audit backend and edge-case test coverage |
| `sweeps-report` | Cross-sweep health dashboard from the state CSVs |
| `user-guide-notebook` | Create or Refactor |
| `validate` | Numerical Accuracy and Backend Parity Check |

Each `description` should be expanded to include *when to use the skill* (spec recommends keywords + trigger conditions). Example for `bench`:
> "Run ASV benchmarks for the current branch against main and report regressions and improvements. Use when the user asks to benchmark, check performance regressions, or compare branches with asv."

### Body normalization (tool-agnostic)
The four current variants differ in argument syntax, state paths, and merge strategy. Replace all tool‑specific tokens:

| Token in source | Canonical replacement |
|---|---|
| `$ARGUMENTS` (`.claude`, `.codex`) | "the user's request" or rephrase to "If the user specifies…" |
| `{{ARGUMENTS}}` (`.kilo`) | "the user's request" |
| Lines like "The prompt is: $ARGUMENTS" | Remove (skills receive request as task context) |
| `/sweep-*`, `/rockout` (slash-commands) | "the `sweep-*` skill", "the `rockout` skill" |
| `.claude/sweep-{name}-state.csv` | `.agent/state/sweep-{name}-state.csv` |
| `.kilo/worktrees/sweep-{name}-state.csv` | `.agent/state/sweep-{name}-state.csv` |
| `.claude/commands/_sweep-common.md` | `../../references/sweep-common.md` |
| `.kilo/command/_sweep-common.md` | `../../references/sweep-common.md` |

### State‑CSV merge strategy
Pick one: the Claude 3‑way text merge (surfaces conflicts). Do **not** use `merge=union`. Update `sweep-common.md` to document only the 3‑way strategy + read‑update‑rewrite cleanup cycle.

### `_sweep-common` → `references/sweep-common.md`
Move the content (drop the leading underscore from filename). Each sweep SKILL.md references it once:
```markdown
See [the shared sweep contract](../../references/sweep-common.md) for module
discovery, flags, the state-CSV format, severity rubric, and the repro gate.
```

### `.cursorrules` → `references/repo-context.md`
Move the architecture/conventions content. Skills reference it where relevant.

## Task list

### Phase 1 — Create the new structure
1. `mkdir -p .agent/skills .agent/references .agent/state`
2. For each of the 28 command files in `.claude/commands/` (excluding `_sweep-common.md`):
   - `mkdir .agent/skills/<name>`
   - Copy body from `.claude/commands/<name>.md`
   - Prepend YAML frontmatter with `name` and `description`
   - Apply body normalization (replace `$ARGUMENTS`, state paths, slash-command refs, merge-strategy text)
   - Write to `.agent/skills/<name>/SKILL.md`
3. Move `_sweep-common.md` → `.agent/references/sweep-common.md`, normalize body.
4. Move `.cursorrules` → `.agent/references/repo-context.md`.

### Phase 2 — Clean up
5. Delete `.claude/`, `.codex/`, `.cursor/`, `.cursorrules`.
6. Delete `.kilo/command/` (keep `.kilo/` itself for Kilo runtime state).
7. Delete empty `commands/` and `generator/` directories.

### Phase 3 — Update supporting files
8. Update `sync.sh`:
   - Replace the 4‑entry `DIRS` array with a single entry: `".agent"`.
   - Scoped `--delete` preserves nothing outside `.agent/`; exclude `state/` from sync.
   - Remove the `.cursorrules` rsync line.
9. Update `.gitignore`:
   - Replace per-tool runtime entries with `.agent/state/sweep-*-state.csv` and `.agent/worktrees/`.
10. Create/update `.gitattributes`:
    ```
    .agent/state/*.csv text
    ```
    (no `merge=union`).
11. Rewrite `README.md` "Layout" section to describe `.agent/` and the Agent Skills format. Update "Distribution" section for the simplified sync.

### Phase 4 — Validate
12. Run `skills-ref validate .agent/skills/<name>` for every skill.
13. Run `./sync.sh /path/to/test-target --dry-run` to verify sync behavior.
14. Review `git status` and `git diff` to confirm deletions and additions are as expected.

## Risks
- **`.kilo/command/` deletion**: `.kilo/` directory itself is preserved (Kilo runtime state, node_modules, plans). Only the `command/` subdir is removed — its content is now in `.agent/skills/`.
- **`sync.sh` behavior change**: Previously synced 4 tool dirs. Now syncs a single `.agent/` dir. Target repos that previously had `.claude/commands/` etc. will need those dirs cleaned up separately (or the sync script can be extended to delete them on first run).
- **Tool compatibility**: Claude Code, Codex, Kilo, and Cursor must all be configured to read skills from `.agent/skills/`. This is a one‑time per‑tool configuration change, not a concern for this repo's structure.