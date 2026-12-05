#!/bin/sh
# 記事AIのサーバー（Lark Base への登録・差し戻しの受け取り・止まったときの知らせ）とのやり取り。
# Claude の API は使わない。サーバーは Lark と記事管理を書き換えるだけ。
#   sh agent.sh check                 サーバーとつながるか
#   sh agent.sh context               編集部の決まり・今ある記事・差し戻し待ちの記事
#   sh agent.sh register 登録.json     下書きを保存したあと、Lark に「確認待ち」の行を作って知らせる
#   sh agent.sh revised 反映.json      差し戻しを反映した本文を入れる
#   sh agent.sh error "内容"           止まったことを Lark に送る
set -u
URL="${SUIKATSU_AGENT_URL:-https://suikatsu-agent.it-master-970.workers.dev/api/editor/pc}"
FILE="$HOME/.config/suikatsu-article/agent-token"
if [ ! -s "$FILE" ]; then
  echo "NO_TOKEN 記事AIのサーバーのトークンがまだ保存されていません。"
  exit 3
fi
TOKEN="$(cat "$FILE")"
# トークンはコマンドの引数に出さず、curl に標準入力から渡す
auth() { printf 'header = "x-pc-token: %s"\n' "$TOKEN"; }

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

send() { # $1=path $2=jsonfile
  out="$(mktemp)"
  code="$(auth | curl -K - -sS -o "$out" -w '%{http_code}' --max-time 120 -X POST \
    -H "Content-Type: application/json" --data-binary "@$2" "$URL/$1")"
  cat "$out"; echo; rm -f "$out"
  case "$code" in 200) return 0 ;; *) echo "NG（$code）"; return 1 ;; esac
}

case "${1:-}" in
  check)
    code="$(auth | curl -K - -s -o /dev/null -w '%{http_code}' --max-time 60 "$URL/context")"
    if [ "$code" = "200" ]; then echo "OK 記事AIのサーバーとつながりました。"; else echo "NG 記事AIのサーバーとつながりませんでした（$code）。"; exit 1; fi
    ;;
  context)
    auth | curl -K - -sS --max-time 120 "$URL/context" || exit 1
    echo
    ;;
  register|revised)
    if [ "$1" = register ]; then only_json "${2:-}" register_; else only_json "${2:-}" revise_; fi
    send "$1" "$2"
    ;;
  error)
    # 改行・タブは空白に、ほかの制御文字は外す。長さはサーバーが1500字で切る（cut はバイトで切り、日本語が壊れるため使わない）
    msg="$(printf '%s' "${2:-（内容なし）}" | tr '\n\r\t' '   ' | tr -d '\000-\037\177' | sed 's/\\/\\\\/g; s/"/\\"/g')"
    tmp="$(mktemp)"
    printf '{"message":"%s"}' "$msg" > "$tmp"
    send error "$tmp"; rc=$?
    rm -f "$tmp"; exit $rc
    ;;
  *)
    echo "使い方：sh agent.sh check | context | register 登録.json | revised 反映.json | error \"内容\""; exit 1 ;;
esac
