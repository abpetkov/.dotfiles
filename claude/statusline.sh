#!/bin/bash
# Claude Code status line. Model and effort on the first line, context and
# rate limits on the second. Limits appear after the first reply.
input=$(cat)

IFS=$'\x1f' read -r model effort ctx_pct five_pct five_reset week_pct <<<"$(
  jq -r '[
    .model.display_name // "Claude",
    .effort.level // "",
    .context_window.used_percentage // "",
    .rate_limits.five_hour.used_percentage // "",
    .rate_limits.five_hour.resets_at // "",
    .rate_limits.seven_day.used_percentage // ""
  ] | map(tostring) | join("\u001f")' <<<"$input"
)"

rgb() { printf '\033[38;2;%sm' "$1"; }
MAUVE=$(rgb "203;166;247")
PEACH=$(rgb "250;179;135")
GREEN=$(rgb "166;227;161")
YELLOW=$(rgb "249;226;175")
RED=$(rgb "243;139;168")
DIM=$(rgb "127;132;156")
RESET=$'\033[0m'
SEP=" ${DIM}│${RESET} "

pct_color() {
  local p=${1%.*}
  if ((p >= 80)); then
    printf '%s' "$RED"
  elif ((p >= 50)); then
    printf '%s' "$YELLOW"
  else printf '%s' "$GREEN"; fi
}

pct() {
  local rounded
  rounded=$(printf '%.0f' "$2")
  printf '%s%s%s %s%s%%%s' "$DIM" "$1" "$RESET" "$(pct_color "$rounded")" "$rounded" "$RESET"
}

line1="${MAUVE}${model}${RESET}"
if [[ -n "$effort" ]]; then
  line1+="${SEP}${DIM}effort${RESET} ${PEACH}${effort}${RESET}"
fi

if [[ -n "$ctx_pct" ]]; then
  line2="$(pct context "$ctx_pct")"
else
  line2="${DIM}context –${RESET}"
fi
if [[ -n "$five_pct" ]]; then
  reset_note=""
  if [[ -n "$five_reset" ]]; then
    reset_note=" ${DIM}resets $(date -r "$five_reset" +%H:%M)${RESET}"
  fi
  line2+="${SEP}$(pct "5h" "$five_pct")${reset_note}"
fi
if [[ -n "$week_pct" ]]; then
  line2+="${SEP}$(pct week "$week_pct")"
fi

printf '%s\n%s\n' "$line1" "$line2"
