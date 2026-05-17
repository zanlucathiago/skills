#!/usr/bin/env bash
# Install one or more skills from this repository into a Claude skills
# directory (~/.claude/skills by default, or <project>/.claude/skills).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
Usage: ./install.sh [options] [skill...]

Install one or more skills from this repository into a Claude skills
directory. Defaults to ~/.claude/skills using symlinks so edits in this
repo are picked up immediately wherever the skill is installed.

Arguments:
  skill...           Names of skills to install (directory names in
                     this repo). Omit and pass --all to install
                     every available skill.

Options:
  --all              Install every skill in the repo.
  --project [PATH]   Install into <PATH>/.claude/skills instead of
                     the global ~/.claude/skills. PATH defaults to
                     the current working directory.
  --copy             Copy files instead of symlinking. Portable, but
                     edits in this repo won't be reflected.
  --force            Overwrite an existing destination.
  --list             List available skills and exit.
  --help, -h         Show this help.

Examples:
  ./install.sh --list
  ./install.sh code-style
  ./install.sh --all
  ./install.sh code-style --project ~/work/my-app
  ./install.sh --all --project              # current directory
EOF
}

list_available_skills() {
  find "$REPO_ROOT" -mindepth 2 -maxdepth 2 -name SKILL.md \
    -not -path '*/.*' \
    | sed -E "s|^${REPO_ROOT}/||; s|/SKILL.md$||" \
    | sort
}

is_skill() {
  [[ -f "$REPO_ROOT/$1/SKILL.md" ]]
}

mode="symlink"
install_all=0
force=0
dest_dir="${HOME}/.claude/skills"
skills=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --help|-h)
      usage
      exit 0
      ;;
    --list)
      list_available_skills
      exit 0
      ;;
    --all)
      install_all=1
      shift
      ;;
    --copy)
      mode="copy"
      shift
      ;;
    --force)
      force=1
      shift
      ;;
    --project)
      shift
      if [[ $# -gt 0 && "$1" != --* ]]; then
        project_root="$1"
        shift
      else
        project_root="$(pwd)"
      fi
      dest_dir="${project_root%/}/.claude/skills"
      ;;
    --*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      skills+=("$1")
      shift
      ;;
  esac
done

if [[ $install_all -eq 1 ]]; then
  if [[ ${#skills[@]} -gt 0 ]]; then
    echo "Error: --all conflicts with explicit skill names." >&2
    exit 1
  fi
  while IFS= read -r skill; do
    skills+=("$skill")
  done < <(list_available_skills)
fi

if [[ ${#skills[@]} -eq 0 ]]; then
  echo "Error: no skills specified. Pass skill names, --all, or --list." >&2
  echo >&2
  usage >&2
  exit 1
fi

mkdir -p "$dest_dir"

for skill in "${skills[@]}"; do
  if ! is_skill "$skill"; then
    echo "Error: '$skill' is not a skill in this repo (no SKILL.md found)." >&2
    echo "Available skills:" >&2
    list_available_skills | sed 's/^/  /' >&2
    exit 1
  fi

  src="$REPO_ROOT/$skill"
  dst="$dest_dir/$skill"

  if [[ -e "$dst" || -L "$dst" ]]; then
    if [[ $force -eq 1 ]]; then
      rm -rf "$dst"
    else
      echo "Skip $skill: $dst already exists (use --force to overwrite)."
      continue
    fi
  fi

  if [[ "$mode" == "symlink" ]]; then
    ln -s "$src" "$dst"
    echo "Linked $skill -> $dst"
  else
    cp -R "$src" "$dst"
    echo "Copied $skill -> $dst"
  fi
done
