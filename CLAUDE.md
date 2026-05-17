# Working in this repository

This is a personal skills repository for Claude Code. Each top-level
directory that contains a `SKILL.md` is an installable skill. The
`install.sh` script symlinks selected skills into a target Claude skills
directory (`~/.claude/skills` by default, or `<project>/.claude/skills`).

## Adding a new skill

1. Create a directory at the repo root: `my-skill/` (lowercase, dash-separated).
2. Inside, add `SKILL.md` with YAML frontmatter:
   ```yaml
   ---
   name: my-skill
   description: <specific trigger describing when the model should invoke this>
   ---
   ```
3. Keep the `name` field equal to the directory name.
4. Add the skill to the table in `README.md`.

## SKILL.md guidelines

- `description` is the matcher. Be specific about WHEN to invoke the
  skill — vague descriptions don't get matched by the model. Include
  concrete keywords ("when writing tests", "when migrating from X to Y",
  "when reviewing pull requests").
- One responsibility per skill. Split if it grows multiple concerns.
- Supporting files (scripts, references, examples) live alongside
  `SKILL.md` in the same directory and ship with the symlink.

## Reserved files at repo root

These are not skills. `install.sh` skips them and anything starting
with a dot:

- `README.md`, `CLAUDE.md`, `LICENSE`, `install.sh`, `.gitignore`

## Install script

Run `./install.sh --help` for usage. Symlink-based by default so edits
in this repo reflect immediately in installed locations. Use `--copy`
if you need a portable snapshot instead.
