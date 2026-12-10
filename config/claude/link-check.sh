#!/bin/sh
# SessionStart hook: warn when a ~/.claude file that install.sh links into ~/configs became a plain file.
# An atomic write (mv, cp, sed -i) replaces the link, and edits then land in a copy ~/configs never sees.
install=${LINK_CHECK_INSTALL:-$(dirname "$(realpath "$0")")/../../install.sh}
[ -f "$install" ] || exit 0

# install.sh is the one list of links, so a new link needs no edit here.
home=${LINK_CHECK_HOME:-$HOME}
broken=""
# shellcheck disable=SC2016 # Match install.sh's literal $INSTALLER_PATH and $HOME text.
targets=$(grep -o 'ln -s "$INSTALLER_PATH/configs/config/claude/[^"]*" "$HOME/\.claude/[^"]*"' "$install" |
  sed 's/.*"\$HOME\/\(\.claude\/[^"]*\)"$/\1/')
while IFS= read -r target; do
  [ -n "$target" ] || continue
  path="$home/$target"
  # A missing file is install.sh's job; only a plain file means drift.
  if [ -e "$path" ] && [ ! -L "$path" ]; then
    broken="$broken ~/$target"
  fi
done <<EOF
$targets
EOF
[ -n "$broken" ] || exit 0

msg="Not linked to ~/configs:${broken}. Diff each against ~/configs/config/claude/, merge into the ~/configs copy, then rerun its ln -s line from install.sh."
jq -n --arg m "$msg" '{systemMessage: $m, hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $m}}'
