-- 卒業論文書式の「本文の分量」を数える Pandoc フィルタ。
-- 書式の定義に合わせ、注・図表（キャプション含む）・画像・引用キー・生の Typst/LaTeX を除外し、
-- 空白類を除いた文字数を数える（英語 lang: en のときは語数）。
-- 目次・参考文献・謝辞・付録は chapters/ に入れなければ自動的に対象外になる。
-- 謝辞や付録を chapters/ に置く場合は、その見出しに {.unnumbered .nocount} を付けると以降の同レベル見出しまで除外される。
local function drop() return {} end

function Pandoc(doc)
  local blocks = pandoc.List()
  local skip_level = nil
  for _, b in ipairs(doc.blocks) do
    if b.t == 'Header' then
      if skip_level and b.level <= skip_level then skip_level = nil end
      if b.classes:includes('nocount') then skip_level = b.level end
    end
    if not skip_level then blocks:insert(b) end
  end
  local body = pandoc.Pandoc(blocks, doc.meta):walk {
    Note = drop, Figure = drop, Table = drop, Image = drop, Cite = drop,
    RawInline = drop, RawBlock = drop, Math = drop,
  }
  local text = pandoc.write(body, 'plain', { wrap_text = 'none' })
  local lang = pandoc.utils.stringify(doc.meta.lang or 'ja')
  local n, unit, min
  if lang:match('^en') then
    n = 0
    for _ in text:gmatch('%S+') do n = n + 1 end
    unit, min = '語', 4000
  else
    n = utf8.len((text:gsub('%s', '')))
    unit, min = '字', 12000
  end
  io.stderr:write(string.format('本文の分量: %d %s（下限 %d %s）%s\n', n, unit, min, unit,
    n >= min and '' or ' ※不足'))
  return pandoc.Pandoc({})
end
