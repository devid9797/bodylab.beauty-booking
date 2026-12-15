#!/usr/bin/env bash
# Compares every deployable file in the repo with what the live site serves (by byte size).
# GitHub Pages occasionally publishes some files as empty (0 bytes); this catches that.
# Usage: tools/verify-live.sh [https://bodylab-beauty.lv]
set -u
BASE="${1:-https://bodylab-beauty.lv}"
cd "$(dirname "$0")/.."
bad=0
while read -r f; do
  loc=$(wc -c < "$f" | tr -d ' ')
  case "$f" in
    index.html) url="$BASE/" ;;
    */index.html) url="$BASE/${f%index.html}" ;;
    *) url="$BASE/$f" ;;
  esac
  live=$(curl -s -o /dev/null -w '%{size_download}' --retry 2 --max-time 30 "$url?v=$RANDOM")
  if [ "$loc" != "$live" ]; then echo "MISMATCH repo=$loc live=$live $f"; bad=$((bad+1)); fi
done < <(git ls-files | grep -vE '^(old/|new/|tools/|apps-script/|cloudflare-worker/|\.|DESIGN|PRODUCT|skills-lock|404\.html|llms\.txt|CNAME)' | grep -E '\.(jpg|png|webp|svg|css|js|html|xml|txt|woff2?)$')
echo "mismatched files: $bad"
[ "$bad" -eq 0 ]
