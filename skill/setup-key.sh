#!/bin/sh
# 記事管理（microCMS）の API キー、または記事AIのサーバーのトークンを、コピーした状態から保存する。
#   sh setup-key.sh          記事管理の API キー
#   sh setup-key.sh agent    記事AIのサーバーのトークン（ソウゾウからお渡しするもの）
# キーはチャットに貼らない。画面にも出さない。保存したあとクリップボードを空にする。
set -u
DIR="$HOME/.config/suikatsu-article"
KIND="${1:-cms}"
if [ "$KIND" = "agent" ]; then FILE="$DIR/agent-token"; NAME="記事AIのサーバーのトークン"; MIN=32; MAX=128
else FILE="$DIR/microcms-key"; NAME="API キー"; MIN=20; MAX=80; fi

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
  ""|*[!A-Za-z0-9_-]*) echo "コピーされている文字が${NAME}の形ではありません。${NAME}をもう一度コピーしてから、もう一度頼んでください。"; exit 1 ;;
esac
if [ "${#KEY}" -lt "$MIN" ] || [ "${#KEY}" -gt "$MAX" ]; then
  echo "コピーされている文字が${NAME}の長さではありません。${NAME}をもう一度コピーしてから、もう一度頼んでください。"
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

echo "${NAME}を保存しました（画面には出していません）。"
if [ "$KIND" = "agent" ]; then sh "$(dirname "$0")/agent.sh" check; else sh "$(dirname "$0")/cms.sh" check; fi
