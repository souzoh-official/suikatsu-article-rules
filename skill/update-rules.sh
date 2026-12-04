#!/bin/sh
# 記事の決まり（rules.md）だけを GitHub の最新にする。スクリプトは入れ替えない
# （スクリプトを変えるときは、弊社がお願いして install.sh を流していただく）。
set -u
URL="https://raw.githubusercontent.com/souzoh-official/suikatsu-article-rules/main/rules.md"
DEST="$HOME/.claude/skills/suikatsu-article/rules.md"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
if curl -fsSL --max-time 30 "$URL?t=$(date +%s)" -o "$TMP" && grep -q '^版：' "$TMP"; then
  mv "$TMP" "$DEST"
  echo "最新の決まりを読みました。"
  grep -m1 '^版：' "$DEST"
else
  if [ -f "$DEST" ]; then
    echo "最新を読めませんでした。前回入れた版のまま使います。"
    grep -m1 '^版：' "$DEST"
    exit 2
  fi
  echo "決まりのファイルがありません。スキルをもう一度入れる必要があります。菊池へお知らせください。"
  exit 1
fi
