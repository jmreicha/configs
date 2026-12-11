#!/bin/sh
# PreToolUse hook on Edit|Write|Bash: deny a write to GitHub, and remind on a file edit, until the skills it needs are loaded.
# Set SKILL_REMINDER_OFF=1 to silence, or SKILL_WINDOW=<calls> to change how recent a load must be for GitHub writes (default 25).
[ "${SKILL_REMINDER_OFF:-}" = 1 ] && exit 0

input=$(cat)
file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty')

# PR and issue bodies are prose written late in long sessions, after the sdlc routing has scrolled away.
# Match gh only where a command starts, including after ! and loop keywords, so `echo gh pr create` stays quiet.
at_cmd='(^|[;&|(!][[:space:]]*|(^|[[:space:]])(until|while|do|then|if|time)[[:space:]]+)gh[[:space:]]+'
if [ -n "$cmd" ]; then
  if printf '%s' "$cmd" | grep -qE "${at_cmd}pr[[:space:]]+create"; then
    skills="agent-tools:docs agent-tools:review agent-tools:pr"
  elif printf '%s' "$cmd" | grep -qE "${at_cmd}pr[[:space:]]+checks"; then
    # Waiting on checks alone misses review bots like Copilot; the pr skill also waits for reviews.
    skills="agent-tools:pr"
  elif printf '%s' "$cmd" | grep -qE "${at_cmd}(pr[[:space:]]+edit.*--body|issue[[:space:]]+(create|edit.*--body))"; then
    skills="agent-tools:docs"
  else
    exit 0
  fi
  file="<gh>"
fi

# JSON is left out: it's mostly config and has no comments, so a reminder there is noise.
case "$file" in
  "<gh>") ;;
  *.tf | *.hcl) skills="agent-tools:terraform agent-tools:testing agent-tools:comments" ;;
  *.sh | *.bash | *.bats | *.py | *.go | *.ts | *.js | *.yaml | *.yml) skills="agent-tools:testing agent-tools:comments" ;;
  *.md) skills="agent-tools:docs" ;;
  *) exit 0 ;;
esac

window=${SKILL_WINDOW:-25}

# Tool calls since the skill's last real load (Skill tool call or slash command, not prose), or none if never loaded.
calls_since_load() {
  [ -f "$transcript" ] || return 1
  n=$(grep -nF -e "\"skill\":\"$1\"" -e "<command-name>/$1<" "$transcript" | tail -n 1 | cut -d: -f1)
  [ -n "$n" ] || return 1
  tail -n +"$((n + 1))" "$transcript" | grep -o '"type":"tool_use"' | wc -l | tr -d ' '
}

missing=""
for skill in $skills; do
  if since=$(calls_since_load "$skill"); then
    # A GitHub write is prose written late in a session, so an old load no longer has the skill's rules in view.
    [ "$file" != "<gh>" ] || [ "$since" -le "$window" ] && continue
  fi
  missing="$missing $skill"
done
[ -n "$missing" ] || exit 0

if [ "$file" = "<gh>" ]; then
  jq -n --arg m "${missing# }" --arg w "$window" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny",
    permissionDecisionReason: ("Skills not loaded in the last " + $w + " tool calls: " + $m + ". Load each with the Skill tool, follow it, then retry.")}}'
else
  jq -n --arg m "${missing# }" '{hookSpecificOutput: {hookEventName: "PreToolUse",
    additionalContext: ("This step needs these skills, which are not loaded: " + $m + ". Load them first, or state in one line why they do not apply.")}}'
fi
