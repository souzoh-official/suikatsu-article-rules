#!/bin/sh
# 記事管理（microCMS）の API キーを、コピーした状態から保存する。
# キーはチャットに貼らない。画面にも出さない。保存したあとクリップボードを空にする。
set -u
DIR="$HOME/.config/suikatsu-article"
FILE="$DIR/microcms-key"

if command -v pbpaste >/dev/null 2>&1; then
  KEY="$(pbpaste)"
elif command -v powershell.exe >/dev/null 2>&1; then
  KEY="$(powershell.exe -NoProfile -Command Get-Clipboard | tr -d '\r')"
else
  echo "クリップボードを読めませんでした。"
  exit 1
fi
KEY="$(printf '%s' "$KEY" | tr -d ' \n\t')"

case "$KEY" in
  ""|*[!A-Za-z0-9_-]*) echo "コピーされている文字が API キーの形ではありません。記事管理で API キーの文字をもう一度コピーしてから、もう一度頼んでください。"; exit 1 ;;
esac
if [ "${#KEY}" -lt 20 ] || [ "${#KEY}" -gt 80 ]; then
  echo "コピーされている文字が API キーの長さではありません。記事管理で API キーの文字をもう一度コピーしてから、もう一度頼んでください。"
  exit 1
fi

mkdir -p "$DIR"
chmod 700 "$DIR"
umask 077
printf '%s' "$KEY" > "$FILE"
chmod 600 "$FILE"

if command -v pbcopy >/dev/null 2>&1; then
  printf '' | pbcopy
elif command -v powershell.exe >/dev/null 2>&1; then
  powershell.exe -NoProfile -Command "Set-Clipboard -Value ' '" >/dev/null 2>&1
fi

echo "API キーを保存しました（画面には出していません）。"
sh "$(dirname "$0")/cms.sh" check
