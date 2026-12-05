#!/bin/sh
# 記事管理（microCMS）とのやり取り。下書きで保存するだけで、公開・書き換え・削除はしない。
#   sh cms.sh check            キーで記事管理を読めるか
#   sh cms.sh titles           今ある記事の題名・slug・カテゴリ・タグ
#   sh cms.sh save 記事.json   下書きで新しく保存する
set -u
DOMAIN="8tegz4844d"
ENDPOINT="column"
FILE="$HOME/.config/suikatsu-article/microcms-key"
API="https://$DOMAIN.microcms.io/api/v1/$ENDPOINT"

if [ ! -s "$FILE" ]; then
  echo "NO_KEY 記事管理の API キーがまだ保存されていません。"
  exit 3
fi
KEY="$(cat "$FILE")"
# キーはコマンドの引数に出さず、curl に標準入力から設定として渡す
auth() { printf 'header = "X-MICROCMS-API-KEY: %s"\n' "$KEY"; }

# 送れるのは、今の作業フォルダにある決まった名前の JSON だけ（ほかのファイルを外へ送らないため）
only_json() { # $1=ファイル名 $2=頭の文字（article_ など）
  case "$1" in
    "$2"*.json) ;;
    *) echo "送れるのは、作業フォルダの $2〜.json だけです：$1"; exit 1 ;;
  esac
  case "$1" in */*|*\\*|*..*) echo "フォルダの区切りを含む名前は使えません：$1"; exit 1 ;; esac
  [ -f "$1" ] && [ ! -L "$1" ] || { echo "ファイルがありません：$1"; exit 1; }
  head -c 1 "$1" | grep -q '{' || { echo "JSON ではありません：$1"; exit 1; }
}

case "${1:-}" in
  check)
    code="$(auth | curl -K - -s -o /dev/null -w '%{http_code}' --max-time 30 "$API?limit=1&fields=id")"
    if [ "$code" = "200" ]; then echo "OK 記事管理を読めました。"; else echo "NG 記事管理を読めませんでした（$code）。キーと、キーの権限（コラムの「GET」「下書きコンテンツの全取得」「POST」）を見てください。"; exit 1; fi
    ;;
  titles)
    # 1回に100件までなので、全部読むまで送る。下書きは、キーに「下書きコンテンツの全取得」があるときだけ入る。
    offset=0
    while :; do
      page="$(auth | curl -K - -sS --max-time 30 "$API?limit=100&offset=$offset&fields=title,slug,category,tags")" || exit 1
      printf '%s\n' "$page"
      total="$(printf '%s' "$page" | sed -n 's/.*"totalCount"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')"
      offset=$((offset + 100))
      [ -n "$total" ] && [ "$offset" -lt "$total" ] || break
    done
    ;;
  save)
    json="${2:-}"
    only_json "$json" article_
    out="$(mktemp)"
    # status=draft は外さない。公開は鈴木様が記事管理で押す。
    code="$(auth | curl -K - -sS -o "$out" -w '%{http_code}' --max-time 60 -X POST \
      -H "Content-Type: application/json" \
      --data-binary "@$json" "$API?status=draft")"
    if [ "$code" = "201" ] || [ "$code" = "200" ]; then
      id="$(sed -n 's/.*"id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$out")"
      echo "OK 下書きで保存しました。"
      echo "ID：$id"
      echo "記事管理で開く：https://$DOMAIN.microcms.io/apis/$ENDPOINT/$id"
      echo "（開けないときは、記事管理のコラムの一覧から、題名で下書きを探してください）"
    else
      echo "NG 保存できませんでした（$code）："
      cat "$out"; echo
      rm -f "$out"; exit 1
    fi
    rm -f "$out"
    ;;
  *)
    echo "使い方：sh cms.sh check | titles | save 記事.json"; exit 1 ;;
esac
