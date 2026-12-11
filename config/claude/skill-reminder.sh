#!/bin/sh
# PreToolUse hook on Edit|Write|Bash: remind, never block, to load the skills a file type or a write to GitHub needs. Set SKILL_REMINDER_OFF=1 to silence.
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

missing=""
for skill in $skills; do
  # Match only a real load (Skill tool call or slash command), not the name mentioned in prose.
  if [ -f "$transcript" ] && grep -qF -e "\"skill\":\"$skill\"" -e "<command-name>/$skill<" "$transcript"; then
    continue
  fi
  missing="$missing $skill"
done
[ -n "$missing" ] || exit 0

jq -n --arg m "${missing# }" '{hookSpecificOutput: {hookEventName: "PreToolUse",
  additionalContext: ("This step needs these skills, which are not loaded: " + $m + ". Load them first, or state in one line why they do not apply.")}}'
