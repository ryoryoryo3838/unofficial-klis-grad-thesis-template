// KLIS 卒業論文 抄録テンプレート（非公式・様式 2）— Pandoc 用 Typst テンプレート
// A4 縦・横書き、上下左右余白 30mm、用紙上端から本文上端まで 60mm、1 ページ厳守。

#let klis-abstract(
  title: none,
  subtitle: none,
  author: none,
  supervisor: none,
  lang: "ja",
  mainfont: none,
  sansfont: none,
  doc,
) = {
  let en = lang == "en"
  let main = if mainfont != none { mainfont } else if en { ("Libertinus Serif", "Noto Serif CJK JP") } else { "Noto Serif CJK JP" }
  let sans = if sansfont != none { sansfont } else if en { ("Noto Sans", "Noto Sans CJK JP") } else { "Noto Sans CJK JP" }
  let dash = if en { "—" } else { "―" }

  set document(title: title, author: if author != none { author } else { () })
  set page(paper: "a4", margin: 30mm, numbering: none)
  // 本文・氏名・指導教員名：明朝体（英文はセリフ体）10.5pt
  set text(font: main, size: 10.5pt, lang: lang, region: if en { "US" } else { "JP" })
  set par(justify: true, leading: 0.8em, spacing: 0.8em, first-line-indent: (amount: 1em, all: true))

  // 標題・氏名ブロック：上余白 30mm から本文上端（用紙上端から 60mm）までの 30mm に収める
  let head = {
    set par(first-line-indent: 0em)
    // 標題：ゴシック体（英文はサンセリフ体）12pt・中央揃
    align(center, text(font: sans, size: 12pt, {
      title
      if subtitle != none [ \ #dash#subtitle#dash]
    }))
    v(0.8em)
    align(right, author)
  }
  context {
    let h = measure(head, width: page.width - 60mm).height
    assert(h <= 30mm, message: "抄録の標題・氏名が用紙上端から 60mm を超えます。標題を短くしてください。")
  }
  block(height: 30mm, width: 100%, spacing: 0pt, head)

  doc

  if supervisor != none {
    v(1em)
    align(right, if en [(Supervisor: #supervisor)] else [（指導教員　#supervisor）])
  }

  context assert(
    counter(page).final().first() == 1,
    message: "抄録が 1 ページに収まっていません（卒業論文書式：2 ページ以上不可）。",
  )
}

#show: doc => klis-abstract(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(author)$
  author: "$for(author)$$author$$sep$, $endfor$",
$endif$
$if(supervisor)$
  supervisor: [$supervisor$],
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
  doc,
)

$body$
