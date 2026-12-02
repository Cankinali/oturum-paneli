#!/bin/bash
# Ekran görüntülerini demo verisinden yeniden üretir (macOS + Google Chrome).
set -e
cd "$(dirname "$0")/.."
PORT=8765
python3 -m http.server $PORT --bind 127.0.0.1 >/dev/null 2>&1 & SRV=$!
trap 'kill $SRV' EXIT
sleep 1
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
shot() { "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
  --window-size="$2" --virtual-time-budget=4000 --screenshot="$PWD/screenshots/$1.png" \
  "http://localhost:$PORT/docs/showcase.html?$3" >/dev/null 2>&1; echo "screenshots/$1.png"; }
shot overview   1240,480 "shots=light-closed,light-open,dark-closed,dark-open"
shot light      420,480  "shots=light-open&nocap"
shot dark       420,480  "shots=dark-open&nocap&bg=dark"
shot setup     720,260  "shots=light-izin,dark-izin&nocap"
shot compact    720,200  "shots=light-closed,dark-closed&nocap"
