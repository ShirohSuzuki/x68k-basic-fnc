#!/bin/sh
# delivery-sync.sh - pull x68k-basic-fnc and copy delivery/ to share folder
# Setup on Pi:
#   git clone https://github.com/ShirohSuzuki/x68k-basic-fnc.git ~/x68k-basic-fnc
#   cp ~/x68k-basic-fnc/delivery-sync.sh ~/ && chmod +x ~/delivery-sync.sh
#   edit DEST below, then add to crontab (crontab -e):
#   * * * * * $HOME/delivery-sync.sh >/dev/null 2>&1
REPO="$HOME/x68k-basic-fnc"
DEST="/home/pi/share"   # <-- Samba share folder path
cd "$REPO" || exit 1
git pull -q --ff-only || exit 1
mkdir -p "$DEST"
cp -f delivery/* "$DEST"/ 2>/dev/null
