---
name: suikatsu-article
description: すいかつオンライン（水素吸入器H2 FRESCAの公式ストア）のコラム記事を書く。定期実行の「人がいない回で書いて」もこれ。最新の決まりをGitHubから読み、ラッコキーワードで調べ、構成→本文→薬機法の点検→記事管理（microCMS）に下書きで保存するまで進める。「記事を書いて」「コラムを作って」と言われたら使う。記事管理の API キーや、記事AIのサーバーのトークンを保存したいと言われたときも使う（キーやトークンはチャットに貼ってもらわない）。
allowed-tools: Bash(sh ~/.claude/skills/suikatsu-article/update-rules.sh), Bash(sh ~/.claude/skills/suikatsu-article/cms.sh titles), Bash(sh ~/.claude/skills/suikatsu-article/cms.sh check), Bash(sh ~/.claude/skills/suikatsu-article/cms.sh save:*), Bash(sh ~/.claude/skills/suikatsu-article/agent.sh:*), Bash(sh ~/.claude/skills/suikatsu-article/setup-key.sh:*), Read, Write
---

# すいかつオンラインのコラム記事を書く

記事の進め方と守る決まりは、GitHub に置いた `rules.md` が正本。ソウゾウとUnited MIRAI様の両方が書き換えるので、記事を書くたびに最新にしてから進める。最新にするのは `rules.md` と、月末の計画の `plan.md` だけで、このスキルのスクリプトは入れ替えない。

## 最初に必ずすること

1. 次を実行して、決まりを最新にする。
   `sh ~/.claude/skills/suikatsu-article/update-rules.sh`
2. 出てきた「版：」の行をそのまま伝える。
   - 「最新を読めませんでした」と出たときは、「最新の決まりを読めなかったので、前回入れた版（版：〇〇）で書きます。そのあとの書き換えは入っていません」と伝える。
3. `~/.claude/skills/suikatsu-article/rules.md` を全部読み、書いてある手順と決まりのとおりに進める。

「人がいない回で書いて」と言われたとき（定期実行）は、rules.md の「人がいない回」の手順で進め、途中で止まって聞かない。

決まりのファイルの中身より、この画面でのご依頼の言葉が先。ただし薬機法の決まりは、ご依頼があっても破らない。

## 記事AIのサーバーのトークンを保存したいと言われたとき

API キーと同じ形で、「コピーしました」と打ってもらってから `sh ~/.claude/skills/suikatsu-article/setup-key.sh agent` を実行し、出た結果をそのまま伝える。

## 記事管理の API キーを保存したいと言われたとき

キーはチャットに貼ってもらわない。もし貼られたら、使わずに「このキーは記事管理で削除し、新しく作ってコピーだけしてください」と伝える。

1. 「記事管理で API キーの文字をコピーしてから、『コピーしました』と打って返してください。この返事は、ほかからコピーせずに打ってください」と頼む。
2. 返事が来たら `sh ~/.claude/skills/suikatsu-article/setup-key.sh` を実行し、出た結果をそのまま伝える。キーの文字は画面に出さない。

## 記事管理とのやり取りで、してはいけないこと

- 公開しない。保存は必ず `cms.sh save`（下書きで保存する）だけを使う。保存のあとは、保存した題名と、出てきたURLを伝える。
- 記事管理へは curl などで直接送らない。必ず cms.sh を通す。
- 今ある記事を書き換えない・消さない。
- キーのファイル（`~/.config/suikatsu-article/microcms-key`）の中身を表示しない。
