# unofficial-klis-grad-thesis-template

筑波大学 情報学群 知識情報・図書館学類（KLIS）の卒業論文を、**Markdown で書いて Pandoc + Typst で PDF に組版する**ための非公式テンプレートです。

> [!IMPORTANT]
> **非公式**のテンプレートです。学類・大学とは無関係で、書式への適合を保証しません。提出前に必ず最新の[卒業論文書式](https://klis.tsukuba.ac.jp/klis-info/wp-content/uploads/2026/04/thesisformat_20260422.pdf)と指導教員の指示を確認してください。

## 組版例

同梱のサンプル（`metadata.yaml`・`chapters/`・`abstract.md`）をそのままビルドした結果です：[論文本体（PDF）](examples/thesis.pdf)／[抄録（PDF）](examples/abstract.pdf)

| 標題紙（様式 1） | 目次 | 本文 | 抄録（様式 2） |
|---|---|---|---|
| ![標題紙](examples/thesis-1.png) | ![目次](examples/thesis-2.png) | ![本文](examples/thesis-3.png) | ![抄録](examples/abstract-1.png) |

| 図表・数式 | 本文末 | 謝辞 | 参考文献 |
|---|---|---|---|
| ![図表](examples/thesis-4.png) | ![本文末](examples/thesis-5.png) | ![謝辞](examples/thesis-6.png) | ![参考文献](examples/thesis-7.png) |

`make examples` で作り直せます。

## できること

- 卒業論文本体（標題紙〔様式 1〕・目次・本文・注・参考文献）を 1 つの PDF に組版
- 抄録（様式 2）を別 PDF で組版（1 ページを超えるとビルドエラー）
- 本文の分量（12,000 字以上／英文 4,000 語以上）の計数
- Pandoc の引用記法 `[@key]` と BibTeX による参考文献（既定は SIST02）
- `@fig:xxx` / `@tbl:xxx` / `@sec:xxx` による図表・節の相互参照
- 脚注を文末注にまとめるオプション

## 必要なもの

- [Pandoc](https://pandoc.org/) 3.x（3.11 で動作確認）
- [Typst](https://typst.app/) 0.14 以降（0.15.1 で動作確認）
- GNU Make
- フォント：Noto Serif CJK JP（本文・明朝）と Noto Sans CJK JP（見出し・ゴシック）。別のフォントは `metadata.yaml` で指定できます

[Devbox](https://www.jetify.com/devbox) があれば `devbox shell` で Pandoc・Typst・Make がそろいます（フォントは別途インストールしてください）。

## 使い方

1. GitHub で **Use this template** を押して自分のリポジトリを作るか、clone する
2. `metadata.yaml` に標題・卒業年月・学籍番号・氏名・指導教員名などを書く
3. `chapters/` に本文を Markdown で書く（ファイル名順に連結されます）
4. `references.bib` に文献を書く（Zotero の Better BibTeX などで書き出したものでよい）
5. `abstract.md` に抄録本文を書く
6. ビルドする

```sh
make            # 論文・抄録・字数計数をまとめて実行
make thesis     # build/thesis.pdf（論文本体）
make abstract   # build/abstract.pdf（抄録）
make count      # 本文の分量を表示
make typ        # 中間の Typst ソースを build/thesis.typ に書き出す（デバッグ用）
```

## ディレクトリ構成

```
metadata.yaml     標題紙・抄録・体裁の設定
chapters/*.md     本文（ファイル名順）
abstract.md       抄録本文
references.bib    参考文献
figures/          図
klis/             テンプレート本体（通常は編集不要）
  thesis.typ        論文用 Pandoc テンプレート
  abstract.typ      抄録用 Pandoc テンプレート
  crossref.lua      図表・節の相互参照
  citeyear.lua      年のみの複数引用 [-@a; -@b] を (2004; 2015) にまとめる
  endnotes.lua      脚注 → 文末注
  count.lua         本文の分量の計数
  sist02.csl        SIST02 の CSL スタイル
examples/         サンプルの組版結果（PDF・PNG）
```

図や `.bib` のパスはリポジトリ直下を基準に書きます（例：`figures/sample.svg`）。

## 書き方の要点

```markdown
# 章見出し

## 節見出し {#sec:method}

括弧付きの引用 [@bates2005]、複数 [@bates2005; @hjorland2007]、ページ指定 [@bates2005, p. 3]。

![図のキャプション](figures/sample.svg){#fig:sample width=60%}

@fig:sample と @{tbl:sample}を参照する。@{sec:method}で述べる。

: 表のキャプション {#tbl:sample}

| 項目 | 件数 |
|:-----|-----:|
| 図書 | 120 |

注は脚注記法で書く[^1]。

[^1]: 注の本文。

# 謝辞 {.unnumbered .nocount}
```

- 参照キーの直後に日本語が続くときは `@{fig:sample}のように` と波括弧で囲みます（囲まないと日本語までキーと解釈されます）。章・節への参照は「第2章」「2.1節」と表示されます
- `{.unnumbered}` で番号なし見出しになります。`{.nocount}` を付けた見出しから次の同レベル見出しまでは字数計数から外れます（謝辞・付録用）
- 引用の形式は、既定では参考文献リストと同じ SIST02 の番号方式です。著者年方式にしたい場合は `metadata.yaml` に `cite-style: apa` などを書きます（Typst の組み込みスタイル名か CSL ファイルのパス）
- 著者名を地の文に書いて年だけ引用するときは `Bates [-@bates2005]`（著者年方式で「Bates (2005)」）。複数なら `[-@a; -@b]`
- SIST02 の番号方式ではページ指定（`p. 3`）が本文中に表示されません。必要なら著者年方式を使ってください

## 書式との対応

| 卒業論文書式の要件 | テンプレートでの扱い |
|---|---|
| A4 縦・横書き・左綴じ | A4、余白 30mm（縦書きには非対応） |
| 一段組、10.5〜12pt で統一 | 一段組。`fontsize` の既定は 10.5pt で、範囲外ならビルドエラー |
| 標題紙・目次・本文・参考文献を含む | 標題紙と目次は自動生成。参考文献は本文で引用した文献から自動生成 |
| 標題紙に標題・卒業年月・学籍番号・氏名・所属（様式 1） | `metadata.yaml` の `title` / `subtitle` / `date` / `student-id` / `author` / `affiliation` |
| 副題は全角ダッシュ（英語は em dash）で挟む | 自動（`―副題―`／`—Subtitle—`） |
| 標題と本文の言語を一致させる | `lang: ja` / `lang: en` で見出し語・既定フォントが切り替わる。標題の言語は自分で合わせる |
| 本文 12,000 字以上（英文 4,000 語以上） | `make count`。注・図表・数式・引用・謝辞（`.nocount`）を除き、空白を除いた文字数を数える |
| 1 つの PDF で提出、セキュリティ設定なし、フォント埋め込み | Typst の出力は暗号化なし・全フォント埋め込み |
| 抄録：標題はゴシック 12pt 中央、氏名・本文・指導教員名は明朝 10.5pt、氏名と指導教員名は右寄せ | `klis/abstract.typ` |
| 抄録：余白 30mm、用紙上端から本文上端まで 60mm、1 ページ | 本文の開始位置を 60mm に固定。標題が 60mm にはみ出す場合と 2 ページ目に及ぶ場合はビルドエラー |

`make count` の値は目安です。何を本文に数えるかに迷う場合は指導教員に確認してください。

## 既知の制限

- 縦書き・右綴じには対応していません
- SIST02 の CSL は編者（editor）だけの文献で編者名を出力しません
- 中間ファイル `build/thesis.typ` を直接 `typst compile` すると、図のパスがずれます。Makefile と同じくリポジトリ直下を `--root` にして標準入力から渡してください

## ライセンス

- テンプレート・フィルタ・Makefile：[MIT License](LICENSE)
- `klis/sist02.csl`：[Citation Style Language styles](https://github.com/citation-style-language/styles) より。CC BY-SA 3.0（作者：Shoji Takahashi ほか）
