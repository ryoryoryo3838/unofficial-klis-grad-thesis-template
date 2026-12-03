#import "@preview/enja-bib:0.1.0"
#let conf(
  title: none,
  subtitle: none,
  id: none,
  author: none,
  authors: none,
  affiliation: none,
  date: none,
  body,
) = {
  // フォント設定（必要に応じて変更してください）
  set document(title: title, author: author)
  set page(
    paper: "a4",
    margin: (left: 30mm, right: 30mm, top: 30mm, bottom: 30mm),
    numbering: "1",
    number-align: center,
  )
  set text(
    font: "Noto Serif CJK JP",
    size: 10.5pt,
    lang: "ja"
  )
  set par(justify: true, leading: 0.8em, first-line-indent: 1em)
  set block(spacing: 1.2em)
  show heading: set block(above: 1.5em, below: 1em)
  set heading(numbering: "1.")

  page(numbering: none)[
    #align(center + horizon)[
      #block(width: 100%, height: 90%)[
        #v(20%) 
        // --- タイトル ---
        #text(size: 18pt, weight: "bold")[#title]
        #v(0.5em)
        // --- サブタイトル ---
        #if subtitle != none [
          #text(size: 14pt)[―#subtitle―] // 書式：副題は全角ダッシュで挟む
        ]
        #v(15%)
        // --- 日付 ---
        #text(size: 12pt)[#date]
        #v(10%)
         // --- 学籍番号・名前 ---
        // 変数が存在する場合のみ表示するチェックを追加
        #if id != none [
          #text(size: 12pt)[#id]
        ]
        #v(0.5em)
        #text(size: 12pt)[#author]

        #v(10%)

        // --- 所属 ---
        #if affiliation != none [
          #for line in affiliation.split("+") {
            text(size: 12pt)[#line]
            v(0.2em)
          }
        ]
        
      ]
    ]
  ]
  outline(indent: {0em})
  pagebreak()
  // counter(heading).update(1)
  body
}

#let notes = state("notes", ())
// 文末脚注用
#let endnote(content) = {
  context {
    let n = notes.get().len()+1
    super("[" + str(n) + "]")
  }
  notes.update(old => old + (content,))
}

#let make-endnotes() = {
  heading(level: 1, numbering: none)[注]
  context {
    let all-notes = notes.get()
    let i = 1
    for note in all-notes {
      [ [#i] #note \ ]
      i += 1
    }
  }
}

#let ycite(..keys) = {
  let year_parts = keys.pos().map(key => {
    let c = cite(key, form:"prose")
    show regex(".*\((\d{4})\)"): it => {
      it.text.match(regex("\((\d{4})\)")).at("captures").first()
    }
    c
  })
  [(#year_parts.join(";"))]
}


#show bibliography: set text(lang: "ja")
#set cite(style: "apa")
#set bibliography(
  title: "参考文献",
  style: "sist02.csl"
)
// --- Pandoc変数の受け渡し（重要） ---
#show: body => conf(
  title: "$title$",
  subtitle: "$if(subtitle)$$subtitle$$endif$",
  date: "$date$",
  // ここでPandocの変数をTypstの文字列として受け取ります
  id: "$if(id)$$id$$endif$", 
  affiliation: "$if(affiliation)$$affiliation$$endif$",
  author: "$author$",
  body,
)
$body$
#make-endnotes()

#bibliography("ref.bib")