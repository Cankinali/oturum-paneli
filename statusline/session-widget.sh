#!/bin/bash
# Oturum Paneli için statusline parçası.
# Claude Code, statusline komutuna her güncellemede oturumun JSON'unu stdin'den verir.
# Bu betik ondan yalnızca ctx yüzdesini ve 5 saat / 7 gün limitlerini alıp
# ~/.claude/session-widget/<session_id>.json dosyasına yazar. Ekrana bir şey basmaz.
#
# Kullanım (mevcut statusline betiğinin en başına):
#   input=$(cat)
#   echo "$input" | bash /yol/oturum-paneli/statusline/session-widget.sh
#   ... kendi statusline çıktın ...
#
# Statusline'ın yoksa: statusline/example-statusline.sh dosyasına bak.
# Gerekli: jq

input=$(cat)
(
  umask 077
  d="$HOME/.claude/session-widget"; mkdir -p "$d"
  id=$(echo "$input" | jq -r '.session_id // ""')
  case "$id" in ''|*[!0-9a-zA-Z-]*) exit 0;; esac
  echo "$input" | jq -c '{id:.session_id,ctx:.context_window.used_percentage,rl:.rate_limits}' > "$d/.$id.$$" && mv -f "$d/.$id.$$" "$d/$id.json"
) >/dev/null 2>&1
exit 0
