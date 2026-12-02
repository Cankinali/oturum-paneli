#!/bin/bash
# Örnek, sade bir statusline: paneli besler ve tek satır özet basar.
# ~/.claude/settings.json:
#   "statusLine": { "type": "command", "command": "bash ~/oturum-paneli/statusline/example-statusline.sh" }
export LC_ALL=C
input=$(cat)
echo "$input" | bash "$(dirname "$0")/session-widget.sh"

dir=$(echo "$input" | jq -r '.workspace.project_dir // .cwd // ""'); dir=${dir/#$HOME/\~}
model=$(echo "$input" | jq -r '.model.display_name // ""')
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // 0')
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // 0')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // 0')
printf "\033[32m%s\033[0m \033[2m|\033[0m ctx %.0f%% \033[2m|\033[0m 5h %.0f%% \033[2m|\033[0m 7d %.0f%% \033[2m|\033[0m %s" "$dir" "$ctx" "$five" "$week" "$model"
