#!/usr/bin/env bash
# Validates mistack repository invariants: canonical skill frontmatter,
# generated Claude Code and Cursor pointers, relative references and Markdown
# links, and the README skill table. Reports formatting warnings.
#
# Exits with code 1 when any error is found.

set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
SKILLS_ROOT="$REPO_ROOT/skills"

errors=()
warnings=()

add_error() { errors+=("$1"); }
add_warning() { warnings+=("$1"); }

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

rel_path() {
  local path="$1"
  if [[ "$path" == "$REPO_ROOT/"* ]]; then
    printf '%s' "${path#"$REPO_ROOT"/}"
  else
    printf '%s' "$path"
  fi
}

extract_field() {
  local file="$1" field="$2" line value=""
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    if [[ "$line" == "$field:"* ]]; then
      value="$(trim "${line#"$field:"}")"
      break
    fi
  done < "$file"
  printf '%s' "$value"
}

check_adapters() {
  local id="$1" name="$2" desc="$3"
  local marker="<!-- mistack-adapter: generated from skills/$id/SKILL.md; edit the canonical source -->"
  local claude="$REPO_ROOT/.claude/skills/$id/SKILL.md"
  local cursor="$REPO_ROOT/.cursor/rules/$id.mdc"
  local rel cname cdesc

  if [[ ! -f "$claude" ]]; then
    add_error "[adapters] missing Claude adapter: .claude/skills/$id/SKILL.md"
  else
    rel="$(rel_path "$claude")"
    if ! grep -Fq "$marker" "$claude"; then
      add_error "[adapters] $rel: missing generated adapter marker"
    fi
    cname="$(extract_field "$claude" name)"
    cdesc="$(extract_field "$claude" description)"
    if [[ "$cname" != "$name" ]]; then
      add_error "[adapters] $rel: name mismatch with canonical skill"
    fi
    if [[ "$cdesc" != "$desc" ]]; then
      add_error "[adapters] $rel: description mismatch with canonical skill (run SyncPointers)"
    fi
    if ! grep -Fq "](../../../skills/$id/SKILL.md)" "$claude"; then
      add_error "[adapters] $rel: pointer to canonical SKILL.md is missing"
    fi
  fi

  if [[ ! -f "$cursor" ]]; then
    add_error "[adapters] missing Cursor rule: .cursor/rules/$id.mdc"
  else
    rel="$(rel_path "$cursor")"
    if ! grep -Fq "$marker" "$cursor"; then
      add_error "[adapters] $rel: missing generated adapter marker"
    fi
    cdesc="$(extract_field "$cursor" description)"
    if [[ "$cdesc" != "$desc" ]]; then
      add_error "[adapters] $rel: description mismatch with canonical skill (run sync)"
    fi
    if ! grep -Fq "](../../skills/$id/SKILL.md)" "$cursor"; then
      add_error "[adapters] $rel: pointer to canonical SKILL.md is missing"
    fi
  fi
}

check_skill_refs() {
  local dir="$1" file="$2" ref
  while IFS= read -r ref; do
    [[ -z "$ref" ]] && continue
    if [[ ! -e "$dir/$ref" ]]; then
      add_error "[refs] $(rel_path "$file") references missing file: $ref"
    fi
  done < <(grep -oE '`(references/[A-Za-z0-9._-]+\.md)`' "$file" | tr -d '`' | sort -u || true)
  while IFS= read -r ref; do
    [[ -z "$ref" ]] && continue
    if [[ ! -e "$dir/$ref" ]]; then
      add_error "[refs] $(rel_path "$file") references missing file: $ref"
    fi
  done < <(grep -oE '`(\.\./[A-Za-z0-9._-]+/SKILL\.md)`' "$file" | tr -d '`' | sort -u || true)
}

check_markdown_links() {
  local files=() f link target base_dir
  [[ -f "$REPO_ROOT/README.md" ]] && files+=("$REPO_ROOT/README.md")
  [[ -f "$REPO_ROOT/integrations/README.md" ]] && files+=("$REPO_ROOT/integrations/README.md")
  files+=("$SKILLS_ROOT"/*/*.md "$SKILLS_ROOT"/*/references/*.md)

  for f in "${files[@]}"; do
    [[ -f "$f" ]] || continue
    base_dir="$(dirname "$f")"
    while IFS= read -r link; do
      [[ -z "$link" ]] && continue
      target="${link#](}"
      target="${target%)}"
      target="$(trim "$target")"
      target="${target%%[[:space:]]*}"
      if [[ -z "$target" || "$target" == \#* || "$target" == http://* || "$target" == https://* || "$target" == mailto:* ]]; then
        continue
      fi
      target="${target#<}"
      target="${target%>}"
      target="${target%%[#]*}"
      target="${target%%[?]*}"
      [[ -z "$target" ]] && continue
      if [[ ! -e "$base_dir/$target" ]]; then
        add_error "[links] $(rel_path "$f"): broken link: $target"
      fi
    done < <(awk 'BEGIN { f = 0 } /^```/ { f = !f; next } f == 0 { print }' "$f" | grep -oE '\]\([^)]+\)' || true)
  done
}

check_readme_table() {
  local readme="$REPO_ROOT/README.md" line in_section=0 link table_id id
  local table_ids=""
  if [[ ! -f "$readme" ]]; then
    add_error "[readme] missing README.md"
    return
  fi
  while IFS= read -r raw || [[ -n "$raw" ]]; do
    line="${raw%$'\r'}"
    if [[ "$line" == "## Skills" ]]; then
      in_section=1
      continue
    fi
    if [[ $in_section -eq 1 ]]; then
      if [[ "$line" == \#\#* ]]; then
        break
      fi
      if [[ "$line" == \|* ]]; then
        while IFS= read -r link; do
          [[ -z "$link" ]] && continue
          table_id="${link#skills/}"
          table_id="${table_id%/SKILL.md}"
          table_ids+="$table_id"$'\n'
        done < <(printf '%s\n' "$line" | grep -oE 'skills/[A-Za-z0-9._-]+/SKILL\.md' || true)
      fi
    fi
  done < "$readme"

  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    if ! grep -Fxq "$id" <<< "$table_ids"; then
      add_error "[readme] README.md Skills table is missing skill: $id"
    fi
  done <<< "$skill_ids"
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    if ! grep -Fxq "$id" <<< "$skill_ids"; then
      add_error "[readme] README.md Skills table references unknown skill: $id"
    fi
  done <<< "$table_ids"
}

check_formatting() {
  local files=() f rel fences
  [[ -f "$REPO_ROOT/README.md" ]] && files+=("$REPO_ROOT/README.md")
  [[ -f "$REPO_ROOT/integrations/README.md" ]] && files+=("$REPO_ROOT/integrations/README.md")
  files+=("$SKILLS_ROOT"/*/*.md "$SKILLS_ROOT"/*/references/*.md)

  for f in "${files[@]}"; do
    [[ -f "$f" ]] || continue
    rel="$(rel_path "$f")"
    if [[ "$(head -c 3 "$f" | od -An -tx1 | tr -d ' \n')" == "efbbbf" ]]; then
      add_warning "[format] $rel: UTF-8 BOM present"
    fi
    if tr -d '\r' < "$f" | grep -qE '[[:blank:]]+$'; then
      add_warning "[format] $rel: trailing whitespace"
    fi
    if [[ -s "$f" && "$(tail -c 1 "$f" | od -An -tx1 | tr -d ' \n')" != "0a" ]]; then
      add_warning "[format] $rel: missing final newline"
    fi
    fences="$(grep -cE '^```' "$f" || true)"
    if (( fences % 2 != 0 )); then
      add_warning "[format] $rel: unbalanced code fences"
    fi
  done
}

echo "Validating mistack at $REPO_ROOT"

skill_ids=""
skill_count=0

if [[ ! -d "$SKILLS_ROOT" ]]; then
  add_error "[metadata] missing skills directory: skills/"
else
  skill_dirs=("$SKILLS_ROOT"/*)
  if (( ${#skill_dirs[@]} == 0 )); then
    add_error "[metadata] no skills found in skills/"
  fi
  for dir in "${skill_dirs[@]}"; do
    [[ -d "$dir" ]] || continue
    id="$(basename "$dir")"
    skill_ids+="$id"$'\n'
    skill_count=$((skill_count + 1))
    file="$dir/SKILL.md"
    if [[ ! -f "$file" ]]; then
      add_error "[metadata] skills/$id: missing SKILL.md"
      continue
    fi

    opened=0
    closed=0
    line_no=0
    name=""
    desc=""
    while IFS= read -r raw || [[ -n "$raw" ]]; do
      line="${raw%$'\r'}"
      line_no=$((line_no + 1))
      if [[ $line_no -eq 1 ]]; then
        if [[ "$line" == "---" ]]; then
          opened=1
          continue
        else
          break
        fi
      fi
      if [[ $opened -eq 1 && $closed -eq 0 ]]; then
        if [[ "$line" == "---" ]]; then
          closed=1
          break
        fi
        case "$line" in
          name:*) name="$(trim "${line#name:}")" ;;
          description:*) desc="$(trim "${line#description:}")" ;;
        esac
      fi
    done < "$file"

    meta_ok=1
    if [[ $line_no -eq 0 || $opened -eq 0 ]]; then
      add_error "[metadata] $(rel_path "$file"): missing opening frontmatter delimiter"
      meta_ok=0
    elif [[ $closed -eq 0 ]]; then
      add_error "[metadata] $(rel_path "$file"): missing closing frontmatter delimiter"
      meta_ok=0
    fi
    if [[ $meta_ok -eq 1 ]]; then
      if [[ -z "$name" ]]; then
        add_error "[metadata] skills/$id/SKILL.md: missing name"
        meta_ok=0
      fi
      if [[ -z "$desc" ]]; then
        add_error "[metadata] skills/$id/SKILL.md: missing description"
        meta_ok=0
      elif (( ${#desc} < 2 )) || [[ "${desc:0:1}" != "'" || "${desc: -1}" != "'" ]]; then
        add_error "[metadata] skills/$id/SKILL.md: description must be single-quoted"
        meta_ok=0
      fi
      if [[ -n "$name" && "$name" != "$id" ]]; then
        add_error "[metadata] skills/$id/SKILL.md: name '$name' does not match directory id '$id'"
        meta_ok=0
      fi
    fi
    if [[ $meta_ok -eq 0 ]]; then
      continue
    fi

    check_adapters "$id" "$name" "$desc"
    check_skill_refs "$dir" "$file"
  done

  claude_root="$REPO_ROOT/.claude/skills"
  if [[ -d "$claude_root" ]]; then
    for entry_path in "$claude_root"/*; do
      [[ -e "$entry_path" || -L "$entry_path" ]] || continue
      entry="$(basename "$entry_path")"
      if [[ ! -d "$entry_path" ]] || ! grep -Fxq "$entry" <<< "$skill_ids"; then
        add_error "[adapters] unexpected entry in .claude/skills: $(rel_path "$entry_path")"
      fi
    done
  else
    add_error "[adapters] missing directory: .claude/skills"
  fi

  cursor_root="$REPO_ROOT/.cursor/rules"
  if [[ -d "$cursor_root" ]]; then
    for entry_path in "$cursor_root"/*; do
      [[ -e "$entry_path" || -L "$entry_path" ]] || continue
      entry="$(basename "$entry_path")"
      if [[ ! -f "$entry_path" || "$entry" != *.mdc ]]; then
        add_error "[adapters] unexpected entry in .cursor/rules: $(rel_path "$entry_path")"
        continue
      fi
      entry_id="${entry%.mdc}"
      if ! grep -Fxq "$entry_id" <<< "$skill_ids"; then
        add_error "[adapters] unexpected rule in .cursor/rules: $(rel_path "$entry_path")"
      fi
    done
  else
    add_error "[adapters] missing directory: .cursor/rules"
  fi

  check_readme_table
  check_markdown_links
  check_formatting
fi

if (( ${#errors[@]} > 0 )); then
  for message in "${errors[@]}"; do
    printf 'error: %s\n' "$message"
  done
fi
if (( ${#warnings[@]} > 0 )); then
  for message in "${warnings[@]}"; do
    printf 'warning: %s\n' "$message"
  done
fi
if (( ${#errors[@]} > 0 )); then
  printf 'FAILED: %d error(s), %d warning(s)\n' "${#errors[@]}" "${#warnings[@]}"
  exit 1
fi
printf 'OK: mistack validation passed (%d skills checked, %d warning(s)).\n' "$skill_count" "${#warnings[@]}"
exit 0
