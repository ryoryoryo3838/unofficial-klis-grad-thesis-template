// KLIS 卒業論文テンプレート（非公式）— Pandoc 用 Typst テンプレート
// 筑波大学 知識情報・図書館学類「卒業論文書式」（2026/04/22 公開版）に準拠することを目指す。
// 使い方は README.md を参照。

#let klis-is-en(lang) = lang == "en"

// ---- 文末注（metadata の endnotes: true のとき klis/endnotes.lua が呼び出す） ----
#let klis-notes = state("klis-notes", ())
#let endnote(body) = {
  klis-notes.update(old => old + (body,))
  context super[#klis-notes.get().len()]
}
#let klis-endnotes(title) = context {
  let notes = klis-notes.final()
  if notes.len() > 0 {
    heading(level: 1, numbering: none, title)
    set par(first-line-indent: 0em, hanging-indent: 2em)
    for (i, n) in notes.enumerate() {
      block[#box(width: 2em)[#super[#(i + 1)]]#n]
    }
  }
}

// ---- 本体 ----
#let klis-thesis(
  title: none,
  subtitle: none,
  date: none,
  student-id: none,
  author: none,
  affiliation: none,
  lang: "ja",
  mainfont: none,
  sansfont: none,
  fontsize: 10.5pt,
  section-numbering: "1.1",
  chapter-pagebreak: true,
  toc-depth: 3,
  doc,
) = {
  let en = klis-is-en(lang)
  assert(
    fontsize >= 10.5pt and fontsize <= 12pt,
    message: "fontsize は 10.5pt〜12pt にしてください（卒業論文書式）。",
  )
  let main = if mainfont != none { mainfont } else if en { ("Libertinus Serif", "Noto Serif CJK JP") } else { "Noto Serif CJK JP" }
  let sans = if sansfont != none { sansfont } else if en { ("Noto Sans", "Noto Sans CJK JP") } else { "Noto Sans CJK JP" }
  let affiliation = if affiliation != none { affiliation } else if en {
    ("College of Knowledge and Library Sciences", "School of Informatics, University of Tsukuba")
  } else {
    ("筑波大学情報学群", "知識情報・図書館学類")
  }
  // 副題は全角ダッシュ（英語は em dash）で挟む
  let dash = if en { "—" } else { "―" }

  set document(title: title, author: if author != none { author } else { () })
  set page(paper: "a4", margin: 30mm)
  set text(font: main, size: fontsize, lang: lang, region: if en { "US" } else { "JP" })
  set par(justify: true, leading: 0.9em, spacing: 0.9em, first-line-indent: (amount: 1em, all: true))
  show heading: set text(font: sans, weight: "bold")
  show heading: set block(above: 1.6em, below: 1em)
  show heading.where(level: 1): set text(size: fontsize * 1.4)
  show heading.where(level: 2): set text(size: fontsize * 1.15)
  show heading.where(level: 1): it => {
    if chapter-pagebreak { pagebreak(weak: true) }
    it
  }
  set heading(numbering: section-numbering)
  // 見出しへの相互参照：「第 2 章」「2.1 節」（英語は Chapter 2 / Section 2.1）
  show ref: it => {
    let el = it.element
    if el == none or el.func() != heading or el.numbering == none { return it }
    let num = numbering(el.numbering, ..counter(heading).at(el.location())).trim(".")
    let label = if el.level == 1 {
      if en [Chapter #num] else [第#{num}章]
    } else {
      if en [Section #num] else [#{num}節]
    }
    link(el.location(), label)
  }
  show figure.caption: set text(size: fontsize * 0.95)
  show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK JP"))

  // ---- 標題紙（様式 1）----
  page(numbering: none, {
    set align(center)
    set par(first-line-indent: 0em)
    v(25%)
    text(font: sans, size: 18pt, weight: "bold", title)
    if subtitle != none {
      v(0.6em)
      text(font: sans, size: 13pt)[#dash#subtitle#dash]
    }
    v(1fr)
    text(size: 12pt, date)
    v(1fr)
    set text(size: 12pt)
    if student-id != none [#student-id \ ]
    author
    v(1fr)
    for line in affiliation [#line \ ]
    v(12%)
  })

  // ---- 目次 ----
  set page(numbering: "i", number-align: center)
  counter(page).update(1)
  outline(title: if en { "Contents" } else { "目次" }, depth: toc-depth, indent: auto)

  // ---- 本文 ----
  pagebreak()
  set page(numbering: "1")
  counter(page).update(1)
  doc
}

#show: doc => klis-thesis(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(student-id)$
  student-id: [$student-id$],
$endif$
$if(author)$
  author: "$for(author)$$author$$sep$, $endfor$",
$endif$
$if(affiliation)$
  affiliation: ($for(affiliation)$[$affiliation$],$endfor$),
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
$if(mainfont)$
  mainfont: "$mainfont$",
$endif$
$if(sansfont)$
  sansfont: "$sansfont$",
$endif$
$if(fontsize)$
  fontsize: $fontsize$,
$endif$
$if(section-numbering)$
  section-numbering: "$section-numbering$",
$endif$
$if(no-chapter-pagebreak)$
  chapter-pagebreak: false,
$endif$
$if(toc-depth)$
  toc-depth: $toc-depth$,
$endif$
  doc,
)

// Typst は文書言語が ja だと CSL の用語を「巻」「号」「ページ」「2005 年」等に訳すため、
// SIST02 の表記（vol., no., p.）に合わせて引用と参考文献リストの中だけ英語ロケールにする。
#show cite: set text(lang: "en")
#show bibliography: set text(lang: "en")
#show bibliography: set par(justify: false)

#let horizontalrule = line(start: (25%, 0%), end: (75%, 0%))
#show figure.where(kind: table): set figure.caption(position: top)
#set table(inset: 6pt, stroke: (x, y) => if y == 0 { (top: 0.8pt, bottom: 0.5pt) })

$if(cite-style)$
#set cite(style: "$cite-style$")
$endif$

$for(header-includes)$
$header-includes$
$endfor$

$body$

$if(endnotes)$
#context klis-endnotes(if text.lang == "en" { "Notes" } else { "注" })
$endif$

$if(citations)$
#context bibliography(
  ($for(bibliography)$"/$bibliography$",$endfor$),
  title: if text.lang == "en" { "References" } else { "参考文献" },
  style: "/$if(csl)$$csl$$else$klis/sist02.csl$endif$",
)
$endif$
