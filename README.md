# すいかつオンライン 記事の決まり

すいかつオンライン（https://suikatsu-online.com/）のコラム記事を、Claude Code で書くときの決まりとスキルです。
スキル「suikatsu-article」は、記事を書くたびにこのリポジトリから最新の `rules.md` とスキルを入れ直してから書き始めます。
`rules.md` を書き換えると、次に書く記事から反映されます（保存から5分ほどかかることがあります）。

最新を読めなかったときは、前回入れた版で書き、そのことを最初に伝えます。

## Claude Code に入れる

Claude Code に次の1文を貼ってください。

```
次のコマンドを実行して、すいかつオンラインの記事のスキルを入れてください。 curl -fsSL https://raw.githubusercontent.com/souzoh-official/suikatsu-article-rules/main/skill/install.sh | sh
```

## 書き換え方（ブラウザだけでできます）

1. このページで `rules.md` を開く
2. 右上の鉛筆の印（Edit this file）を押す
3. 文を書き換え、いちばん上の「版：」の日付と版を変える（例：「版：2026-12-20 第3版」）
4. 右上の「Commit changes...」を押し、何を変えたかを1行書いて保存する

前の版は「History」からいつでも見られ、戻すこともできます。
薬機法の「書いてはいけない言葉」を減らすときは、ソウゾウの菊池にひとこと知らせてください。

## 置いてあるもの

- `rules.md`：記事の進め方と、必ず守ること（薬機法・呼び方・製品と価格・すいかつオンラインだけが書けること）
- `skill/SKILL.md`：Claude Code に入れるスキル（書く前に最新にして `rules.md` を読む）
- `skill/install.sh`：スキルを入れる・最新にする
- `skill/setup-key.sh`：記事管理の API キーを、コピーした状態から保存する（キーはチャットに貼らない）
- `skill/cms.sh`：記事管理に下書きで保存する（公開・書き換え・削除はしない）

記事管理の API キーは、パソコンの中（`~/.config/suikatsu-article/`）にだけ置き、このリポジトリには入れません。
