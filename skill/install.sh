#!/bin/sh
# すいかつオンラインの記事スキルを、GitHub の最新の版で入れる（入っていれば最新にする）。
# 記事管理の API キーは別の場所（~/.config/suikatsu-article/）に置くので、ここでは消えない。
set -u
BASE="https://raw.githubusercontent.com/souzoh-official/suikatsu-article-rules/main"
DEST="$HOME/.claude/skills/suikatsu-article"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ok=1
for pair in "rules.md:rules.md" "skill/SKILL.md:SKILL.md" "skill/cms.sh:cms.sh" "skill/setup-key.sh:setup-key.sh" "skill/install.sh:install.sh"; do
  src="${pair%%:*}"; name="${pair##*:}"
  if ! curl -fsSL --max-time 30 "$BASE/$src?t=$(date +%s)" -o "$TMP/$name" || [ ! -s "$TMP/$name" ]; then
    ok=0
    echo "読めませんでした：$src"
  fi
done

if [ "$ok" -ne 1 ]; then
  if [ -f "$DEST/rules.md" ]; then
    echo "最新を読めませんでした。前回入れた版のまま使います。"
    grep -m1 '^版：' "$DEST/rules.md"
    exit 2
  fi
  echo "スキルを入れられませんでした。インターネットにつながっているかを見てください。"
  exit 1
fi

mkdir -p "$DEST"
for f in rules.md SKILL.md cms.sh setup-key.sh install.sh; do
  mv "$TMP/$f" "$DEST/$f"
done
chmod +x "$DEST/cms.sh" "$DEST/setup-key.sh" "$DEST/install.sh"
echo "最新の決まりを入れました。"
grep -m1 '^版：' "$DEST/rules.md"
