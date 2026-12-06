#!/usr/bin/env bash
# Herdr runs this when a workspace or worktree is created.
# macOS ships bash 3.2, so this stays compatible with that.
set -uo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

tab_labels=(agents review code server)

mode="${1:-workspace}"
herdr_bin="${HERDR_BIN_PATH:-herdr}"

workspace_id="${HERDR_WORKSPACE_ID:-}"
if [[ -z "$workspace_id" ]]; then
  workspace_id=$(printf '%s' "${HERDR_PLUGIN_EVENT_JSON:-}" | jq -r '
    .. | objects | select(has("workspace_id")) | .workspace_id
  ' 2>/dev/null | head -n 1)
fi
[[ -n "$workspace_id" && "$workspace_id" != "null" ]] || exit 0

facts=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  facts=$("$herdr_bin" workspace list 2>/dev/null | jq -r --arg id "$workspace_id" '
    .result.workspaces[] | select(.workspace_id == $id) |
    [
      (if .worktree.is_linked_worktree == true then "linked" else "plain" end),
      (.active_tab_id // ""),
      (.tab_count // 0 | tostring),
      (.worktree.checkout_path // ""),
      (.worktree.repo_root // "")
    ] | join("|")
  ' 2>/dev/null) || facts=""
  [[ -n "$facts" ]] && break
  sleep 0.2
done
[[ -n "$facts" ]] || exit 0

IFS='|' read -r kind active_tab tab_count checkout_path repo_root <<< "$facts"

if [[ "$mode" == "worktree" && "$kind" != "linked" ]]; then exit 0; fi
if [[ "$mode" == "workspace" && "$kind" == "linked" ]]; then exit 0; fi

# .husky/_ is gitignored and only `husky install` writes it, but worktrees share
# the repo's relative core.hooksPath, so a new one runs hooks that can't source it.
if [[ "$mode" == "worktree" && -d "$repo_root/.husky/_" && -d "$checkout_path/.husky" && ! -e "$checkout_path/.husky/_" ]]; then
  cp -R "$repo_root/.husky/_" "$checkout_path/.husky/_"
fi

[[ "$tab_count" == "1" && -n "$active_tab" ]] || exit 0

cwd=$("$herdr_bin" pane list --workspace "$workspace_id" 2>/dev/null | jq -r '
  .result.panes[] | select(.cwd != null and .cwd != "") | .cwd
' 2>/dev/null | head -n 1) || cwd=""

"$herdr_bin" tab rename "$active_tab" "${tab_labels[0]}" >/dev/null 2>&1

index=1
while (( index < ${#tab_labels[@]} )); do
  if [[ -n "$cwd" ]]; then
    "$herdr_bin" tab create --workspace "$workspace_id" --label "${tab_labels[$index]}" \
      --cwd "$cwd" --no-focus >/dev/null 2>&1
  else
    "$herdr_bin" tab create --workspace "$workspace_id" --label "${tab_labels[$index]}" \
      --no-focus >/dev/null 2>&1
  fi
  index=$((index + 1))
done

"$herdr_bin" tab focus "$active_tab" >/dev/null 2>&1
exit 0
