#!/bin/sh
# すいかつオンラインの記事スキルを入れる（最初の1回と、弊社がスクリプトを変えたときだけ流す）。
# 書くたびに最新にするのは rules.md と plan.md だけ（update-rules.sh）。
# 記事管理の API キーは別の場所（~/.config/suikatsu-article/）に置くので、ここでは消えない。
set -u
BASE="https://raw.githubusercontent.com/souzoh-official/suikatsu-article-rules/main"
DEST="$HOME/.claude/skills/suikatsu-article"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ok=1
for pair in "rules.md:rules.md" "skill/SKILL.md:SKILL.md" "skill/cms.sh:cms.sh" "skill/setup-key.sh:setup-key.sh" "skill/install.sh:install.sh" "skill/update-rules.sh:update-rules.sh" "skill/agent.sh:agent.sh"; do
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
for f in rules.md SKILL.md cms.sh setup-key.sh install.sh update-rules.sh agent.sh; do
  mv "$TMP/$f" "$DEST/$f"
done
chmod +x "$DEST/cms.sh" "$DEST/setup-key.sh" "$DEST/install.sh" "$DEST/update-rules.sh" "$DEST/agent.sh"
# 定期実行で「してよいか」と聞かれて止まらないように、記事のプログラムだけを許可する設定を、
# 今の作業フォルダ（すいかつ記事）に置く。もう設定があるときは書き換えない。
if [ ! -e ".claude/settings.json" ]; then
  mkdir -p .claude
  cat > .claude/settings.json <<'JSON'
{
  "permissions": {
    "allow": [
      "Bash(sh ~/.claude/skills/suikatsu-article/update-rules.sh)",
      "Bash(sh ~/.claude/skills/suikatsu-article/cms.sh titles)",
      "Bash(sh ~/.claude/skills/suikatsu-article/cms.sh check)",
      "Bash(sh ~/.claude/skills/suikatsu-article/cms.sh save article_:*)",
      "Bash(sh ~/.claude/skills/suikatsu-article/agent.sh check)",
      "Bash(sh ~/.claude/skills/suikatsu-article/agent.sh context)",
      "Bash(sh ~/.claude/skills/suikatsu-article/agent.sh register register_:*)",
      "Bash(sh ~/.claude/skills/suikatsu-article/agent.sh revised revise_:*)",
      "Bash(sh ~/.claude/skills/suikatsu-article/agent.sh error:*)",
      "WebFetch(domain:suikatsu-online.com)"
    ]
  }
}
JSON
  echo "このフォルダに、記事のプログラムを許可する設定を置きました：$(pwd)/.claude/settings.json"
else
  echo "このフォルダにはもう設定があるので、書き換えていません：$(pwd)/.claude/settings.json"
fi
echo "スキルを入れました。次は、新しい会話を開いてから進めてください。"
grep -m1 '^版：' "$DEST/rules.md"
