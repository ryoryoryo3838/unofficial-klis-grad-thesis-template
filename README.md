# unofficial-klis-grad-thesis-template

筑波大学 情報学群 知識情報・図書館学類（KLIS）の卒業論文を、**Markdown で書いて Pandoc + Typst で PDF に組版する**ための非公式テンプレートです。

> [!IMPORTANT]
> **非公式**のテンプレートです。学類・大学とは無関係で、書式への適合を保証しません。提出前に必ず最新の[卒業論文書式](https://klis.tsukuba.ac.jp/klis-info/wp-content/uploads/2026/04/thesisformat_20260422.pdf)と指導教員の指示を確認してください。

## 組版例

同梱のサンプル（`src/`・`author.json`・`ref.bib`）をそのまま組版した結果です：[PDF](examples/paper.pdf)

| 標題紙 | 目次 | 本文（引用記法の一覧表・引用文） | 本文（図表） | 注・参考文献 |
|---|---|---|---|---|
| ![標題紙](examples/paper-1.png) | ![目次](examples/paper-2.png) | ![本文](examples/paper-3.png) | ![図表](examples/paper-4.png) | ![注・参考文献](examples/paper-5.png) |

## ファイル構成

```
compile.sh        組版コマンド（pandoc → typst）
template.typ      Pandoc 用の Typst テンプレート（標題紙・目次・本文・注・参考文献）
author.json       学籍番号・氏名・所属
src/*.md          本文（compile.sh に書いた順に連結）
ref.bib           参考文献（BibLaTeX）
sist02.csl        参考文献リストの書式（SIST02。note フィールドの順に並べる）
figures/          図
tools/generate_sortkey.py  ref.bib の note にソートキーを入れる補助スクリプト
```

## 必要なもの

- [Pandoc](https://pandoc.org/) 3.x
- [Typst](https://typst.app/) **0.14.2**（0.15 以降では日本語の文書で参考文献が「2005 年」「巻」「号」のように訳され、`#ycite` の表示も崩れます）
- フォント：Noto Serif CJK JP
- インターネット接続（初回の組版で Typst パッケージ `@preview/enja-bib` を取得します）

[Devbox](https://www.jetify.com/devbox) を使うと、このリポジトリで動作確認したバージョン（Typst 0.14.2・Pandoc）がそろいます。

## 組版のしかた

### Devbox を使う場合（推奨）

```sh
# 初回のみ：Devbox をインストール（https://www.jetify.com/devbox/docs/installing_devbox/）
curl -fsSL https://get.jetify.com/devbox | bash

cd unofficial-klis-grad-thesis-template
devbox install              # 初回のみ：Typst 0.14.2 と Pandoc を取得
devbox run -- bash compile.sh
```

`devbox shell` に入ってから `bash compile.sh` を実行しても同じです。

### Pandoc と Typst を自分で入れる場合

```sh
pandoc --version            # 3.x であること
typst --version             # 0.14.2 であること
bash compile.sh
```

### 出力

`output/paper.pdf` に論文の PDF ができます。提出用のファイル名は自分で付けてください（例：`卒論_学籍番号_氏名.pdf`）。

`compile.sh` の中身は次の 1 コマンドです。章のファイルを増やしたら、ここに並べます（並べた順に連結されます）。

```sh
pandoc \
    src/1はじめに.md \
    src/2本論.md \
    src/3おわりに.md \
    -o "output/paper.pdf" \
    --pdf-engine=typst \
    --metadata-file=author.json \
    --template=template.typ
```

うまくいかないときは、`--pdf-engine=typst` と `-o output/paper.pdf` の代わりに `-t typst -s -o output/paper.typ` を指定すると、Pandoc が生成した Typst ソースを確認できます。

## 書き方

### 標題紙の情報

標題・副題・卒業年月は最初の章ファイル（`src/1はじめに.md`）の冒頭に書きます。

```yaml
---
title: "大学図書館におけるCiNiiの利用"
subtitle: "筑波大学附属図書館における事例調査"
date: "20XX年3月"
---
```

学籍番号・氏名・所属は `author.json` に書きます。所属の `+` は改行になります。

```json
{
    "author": "春日 花子",
    "id": "20XXXXXXX",
    "affiliation": "筑波大学情報学群 + 知識情報・図書館学類"
}
```

### 文献の引用

引用は Typst の記法を `` `...`{=typst} `` で囲んで書きます。本文中の引用は著者年方式（APA）、参考文献リストは SIST02 で出力されます。

| 書き方 | 出力 |
|---|---|
| `` `@bates_2005`{=typst} `` | (Bates, 2005) |
| `` `@bates_2005 @hjorland_2007`{=typst} `` | (Bates, 2005; Hjørland, 2007) |
| `` `@hjorland_2007[p.1448]`{=typst} `` | (Hjørland, 2007, p.1448) |
| ``Hjørland`#ycite(<hjorland_2007>)`{=typst}`` | Hjørland(2007) |
| ``Bates`#ycite(<bates_2005>, <bates_2006>)`{=typst}`` | Bates(2005;2006) |

`#ycite` は、著者名を地の文に書いて年だけを括弧で示すときに使います。

### 引用文

短い引用（文中引用）は、かぎ括弧（英文なら “ ”）で括って本文中に書き、直後に出典を付けます。

```markdown
Bates は情報を “the pattern of organization of matter and energy” と定義している`@bates_2005`{=typst}。
```

長い一節の引用（ブロック引用）は、行頭に `>` を付けて段落を独立させます。字下げされた段落として組まれます。

```markdown
Bates`#ycite(<bates_2005>)`{=typst}は情報・知識を次のように定義している。

> Information 1 is defined as the pattern of organization of matter and energy. ...
```

### 注

注は文末（参考文献の前）に「注」としてまとめて出力されます。

```markdown
研究会が始まっている。`#endnote[知識組織論研究会. https://sites.google.com/view/korgj/ (参照 2026-1-5)]`{=typst}
```

### 改ページ

章の終わりで改ページするには、章ファイルの末尾に次の 1 行を書きます。

```markdown
`#pagebreak()`{=typst}
```

### 参考文献の並び順

`sist02.csl` は、参考文献を `ref.bib` の各文献の `note` フィールドの順に並べます。`note` に著者名（日本語文献なら読みのひらがな）を入れてください。

```bibtex
@book{nemoto_2017,
  title  = {情報リテラシーのための図書館：日本の教育制度と図書館の改革},
  author = {根本, 彰},
  date   = {2017},
  note   = {ねもと}
}
```

`tools/generate_sortkey.py` は、`note` にソートキーを自動で入れる補助スクリプトです（`bibtexparser` と `pykakasi` が必要）。

```sh
python tools/generate_sortkey.py ref.bib
```

## 書式との対応

| 卒業論文書式の要件 | テンプレートでの扱い |
|---|---|
| A4 縦・横書き | A4、余白 30mm |
| 一段組、10.5〜12pt で統一 | 一段組、Noto Serif CJK JP 10.5pt |
| 標題紙・目次・本文・参考文献を含む | 標題紙と目次は自動生成。参考文献は本文で引用した文献から自動生成 |
| 標題紙に標題・卒業年月・学籍番号・氏名・所属（様式 1） | YAML の `title` / `subtitle` / `date` と `author.json` |
| 副題は全角ダッシュで挟む | 自動（`―副題―`） |
| 本文 12,000 字以上（英文 4,000 語以上） | 自動では数えません。各自で確認してください |
| 1 つの PDF、セキュリティ設定なし、フォント埋め込み | Typst の出力は暗号化なし・全フォント埋め込み |

抄録（様式 2）は論文とは別に、学類配布の Word テンプレートで作成してください。

## ライセンス

- テンプレート・スクリプト：[MIT License](LICENSE)
- `sist02.csl`：[Citation Style Language styles](https://github.com/citation-style-language/styles) の SIST02 を元に、並び順を変更したもの。CC BY-SA 3.0（原作者：Shoji Takahashi ほか）
