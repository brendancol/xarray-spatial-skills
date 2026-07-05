# xarray-spatial-skills

The AI-assistant tooling for
[xarray-spatial](https://github.com/xarray-contrib/xarray-spatial) and
xarray-spatial-contrib: the skills and rules that run automated code audits,
sweeps, and reviews across several AI coding tools.

These files used to live in the library repo. They were moved here so the
library repo stays focused on library code and the tooling has one source of
truth.

## Layout

Skills are organized in a single `.agent/` directory using the
[Agent Skills format](https://agentskills.io/specification):

| Path | Purpose |
|------|---------|
| `.agent/skills/` | One subdirectory per skill, each containing a `SKILL.md` |
| `.agent/references/` | Shared reference material (sweep contract, repo context) |
| `.agent/state/` | Runtime state (gitignored) |

Each skill is a self-contained directory with a `SKILL.md` file that has
YAML frontmatter (`name`, `description`) and a markdown body. The same
skills work across Claude Code, Codex, Kilo, and Cursor.

## Runtime artifacts (not tracked)

When the skills run, they read and write state to `.agent/state/`
(`sweep-*-state.csv`) and create worktrees under `.agent/worktrees/`. That
state is generated wherever the tooling runs and is gitignored here (see
`.gitignore`), so it isn't part of the versioned tooling.

## Distribution

This repo holds the definitions. Copy them into a target repo with `sync.sh`:

```bash
./sync.sh /path/to/xarray-spatial-contrib            # apply
./sync.sh /path/to/xarray-spatial-contrib --dry-run  # preview
```

`sync.sh` mirrors the `.agent/` directory into the target, excluding
`state/` so the target's own runtime state stays put. Deletions are scoped
to `.agent/`, so a skill removed here is removed in the target. Check
`git status` and `git diff` in the target, then commit there.