#!/usr/bin/env bash
# Installs mistack adapters for Claude Code and Cursor, or synchronizes the
# checked-in project adapters.
#
# The canonical skill content lives in skills/. This script never copies skill
# content. It creates Claude Code symlinks to the canonical skill directories,
# generates thin Cursor rule pointers for a project, or regenerates the
# checked-in .claude/skills and .cursor/rules pointers with relative paths.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
SKILLS_ROOT="$REPO_ROOT/skills"

usage() {
  cat <<'EOF'
Usage:
  ./integrations/install.sh claude [--claude-dir PATH] [--dry-run] [--force]
  ./integrations/install.sh cursor [--project PATH] [--dry-run] [--force]
  ./integrations/install.sh all [--project PATH] [--dry-run] [--force]
  ./integrations/install.sh sync [--dry-run] [--force]

Targets:
  claude  Create symlinks in ~/.claude/skills (or CLAUDE_SKILLS_DIR/--claude-dir).
  cursor  Generate .cursor/rules/*.mdc in the project (default: current directory).
  all     Run claude and cursor.
  sync    Regenerate the repository's checked-in .claude/skills and .cursor/rules pointers.

Options:
  --project PATH     Project directory for cursor/all (default: current directory).
  --claude-dir PATH  Override the Claude skills directory.
  --dry-run, -n      Print actions without writing files or creating links.
  --force, -f        Replace existing non-generated pointer/rule files.
  -h, --help         Show this help.
EOF
}

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

read_meta() {
  local dir="$1"
  local file="$dir/SKILL.md"
  local line name="" desc=""
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    case "$line" in
      name:*) name="${line#name:}" ;;
      description:*) desc="${line#description:}" ;;
    esac
  done < "$file"

  name="$(trim "$name")"
  desc="$(trim "$desc")"
  local sq="'"
  if (( ${#desc} >= 2 )) && [[ "${desc:0:1}" == "$sq" && "${desc: -1}" == "$sq" ]]; then
    desc="${desc:1:${#desc}-2}"
    local double_sq="''"
    desc="${desc//$double_sq/$sq}"
  fi
  if [[ -z "$name" || -z "$desc" ]]; then
    echo "Missing name or description in $file" >&2
    exit 1
  fi
  printf '%s\n%s\n' "$name" "$desc"
}

target=""
project="."
claude_dir="${CLAUDE_SKILLS_DIR:-${HOME:-}/.claude/skills}"
dry_run=0
force=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    claude|cursor|all|sync)
      if [[ -n "$target" ]]; then
        echo "Only one target may be specified." >&2
        exit 2
      fi
      target="$1"
      shift
      ;;
    --project)
      if [[ $# -lt 2 ]]; then
        echo "--project requires a path." >&2
        exit 2
      fi
      project="$2"
      shift 2
      ;;
    --claude-dir)
      if [[ $# -lt 2 ]]; then
        echo "--claude-dir requires a path." >&2
        exit 2
      fi
      claude_dir="$2"
      shift 2
      ;;
    --dry-run|-n)
      dry_run=1
      shift
      ;;
    --force|-f)
      force=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$target" ]]; then
  usage >&2
  exit 2
fi
if [[ -z "$claude_dir" || "$claude_dir" == "/.claude/skills" ]]; then
  echo "HOME is not set and --claude-dir was not provided." >&2
  exit 1
fi
if [[ ! -d "$SKILLS_ROOT" ]]; then
  echo "Skills root not found: $SKILLS_ROOT" >&2
  exit 1
fi

shopt -s nullglob
all_dirs=("$SKILLS_ROOT"/*)
skill_dirs=()
for dir in "${all_dirs[@]}"; do
  if [[ -d "$dir" && -f "$dir/SKILL.md" ]]; then
    skill_dirs+=("$dir")
  fi
done
if (( ${#skill_dirs[@]} == 0 )); then
  echo "No skills found in $SKILLS_ROOT" >&2
  exit 1
fi

write_generated_file() {
  local dest="$1"
  local content="$2"
  local marker="$3"
  if [[ -e "$dest" && $force -eq 0 ]]; then
    if ! grep -Fq -- "$marker" "$dest"; then
      echo "Skipping existing non-generated file: $dest (use --force to replace)" >&2
      return 0
    fi
  fi
  if [[ $dry_run -eq 1 ]]; then
    echo "[dry-run] write $dest"
    return 0
  fi
  mkdir -p -- "$(dirname -- "$dest")"
  printf '%s\n' "$content" > "$dest"
}

install_claude() {
  echo "Claude skills directory: $claude_dir"
  if [[ $dry_run -eq 0 ]]; then
    mkdir -p -- "$claude_dir"
  fi
  local skill_dir id dest canonical current
  for skill_dir in "${skill_dirs[@]}"; do
    id="$(basename -- "$skill_dir")"
    dest="$claude_dir/$id"
    canonical="$(cd -- "$skill_dir" && pwd -P)"
    if [[ -L "$dest" ]]; then
      current="$(readlink "$dest" 2>/dev/null || true)"
      if [[ -n "$current" && "$current" != /* ]]; then
        current="$(cd -- "$(dirname -- "$dest")" && cd -- "$current" 2>/dev/null && pwd -P || true)"
      fi
      if [[ -n "$current" && ( "$current" == "$skill_dir" || "$current" == "$canonical" ) ]]; then
        echo "ok   $id"
        continue
      fi
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
      echo "skip $id: destination exists and is not a symlink to the canonical skill" >&2
      continue
    fi
    if [[ $dry_run -eq 1 ]]; then
      echo "[dry-run] link $dest -> $skill_dir"
    else
      ln -s "$skill_dir" "$dest"
      echo "link $id"
    fi
  done
}

install_cursor() {
  if [[ ! -d "$project" ]]; then
    echo "Project path not found: $project" >&2
    exit 1
  fi
  local project_abs repo_abs
  project_abs="$(cd -- "$project" && pwd -P)"
  repo_abs="$(cd -- "$REPO_ROOT" && pwd -P)"
  if [[ "$project_abs" == "$repo_abs" ]]; then
    echo "Warning: ProjectPath is the mistack repository; use 'sync' to keep relative adapters." >&2
    return 0
  fi
  local rules_dir="$project_abs/.cursor/rules"
  echo "Cursor rules directory: $rules_dir"
  if [[ $dry_run -eq 0 ]]; then
    mkdir -p -- "$rules_dir"
  fi

  local skill_dir id meta desc sq desc_escaped file marker dest template content
  sq="'"
  for skill_dir in "${skill_dirs[@]}"; do
    id="$(basename -- "$skill_dir")"
    meta="$(read_meta "$skill_dir")"
    desc="${meta#*$'\n'}"
    desc_escaped="${sq}${desc//$sq/$sq$sq}${sq}"
    file="$(cd -- "$skill_dir" && pwd -P)/SKILL.md"
    marker="<!-- mistack-adapter: generated from skills/$id/SKILL.md; edit the canonical source -->"
    dest="$rules_dir/$id.mdc"
    template="$(cat <<'EOF'
---
description: __DESC__
alwaysApply: false
---

# __ID__ - adapter

__MARKER__

This rule is a pointer, not the canonical skill. Read and follow:

`__FILE__`

The canonical file is the source of truth. Do not duplicate or paraphrase it.
EOF
)"
    content="${template//__DESC__/$desc_escaped}"
    content="${content//__ID__/$id}"
    content="${content//__MARKER__/$marker}"
    content="${content//__FILE__/$file}"
    write_generated_file "$dest" "$content" "$marker"
  done
}

sync_pointers() {
  local claude_root="$REPO_ROOT/.claude/skills"
  local cursor_root="$REPO_ROOT/.cursor/rules"
  local skill_dir id meta name desc sq desc_escaped marker dest template content
  sq="'"
  for skill_dir in "${skill_dirs[@]}"; do
    id="$(basename -- "$skill_dir")"
    meta="$(read_meta "$skill_dir")"
    name="${meta%%$'\n'*}"
    desc="${meta#*$'\n'}"
    desc_escaped="${sq}${desc//$sq/$sq$sq}${sq}"
    marker="<!-- mistack-adapter: generated from skills/$id/SKILL.md; edit the canonical source -->"

    dest="$claude_root/$id/SKILL.md"
    template="$(cat <<'EOF'
---
name: __NAME__
description: __DESC__
---

# __ID__ - adapter

__MARKER__

This file is a pointer, not the canonical skill. Read and follow:

[`skills/__ID__/SKILL.md`](../../../skills/__ID__/SKILL.md)

The path is relative to this file and to the repository root: `skills/__ID__/SKILL.md`. Do not duplicate or paraphrase the canonical content.
EOF
)"
    content="${template//__DESC__/$desc_escaped}"
    content="${content//__NAME__/$name}"
    content="${content//__ID__/$id}"
    content="${content//__MARKER__/$marker}"
    write_generated_file "$dest" "$content" "$marker"

    dest="$cursor_root/$id.mdc"
    template="$(cat <<'EOF'
---
description: __DESC__
alwaysApply: false
---

# __ID__ - adapter

__MARKER__

This rule is a pointer, not the canonical skill. Read and follow:

[`skills/__ID__/SKILL.md`](../../skills/__ID__/SKILL.md)

The path is relative to this rule and to the repository root: `skills/__ID__/SKILL.md`. Do not duplicate or paraphrase the canonical content.
EOF
)"
    content="${template//__DESC__/$desc_escaped}"
    content="${content//__ID__/$id}"
    content="${content//__MARKER__/$marker}"
    write_generated_file "$dest" "$content" "$marker"
  done
}

case "$target" in
  claude)
    install_claude
    ;;
  cursor)
    install_cursor
    ;;
  all)
    install_claude
    install_cursor
    ;;
  sync)
    sync_pointers
    ;;
esac
