-- 年のみの引用 [-@a; -@b] を「(2004; 2015)」にまとめる。
-- Pandoc の Typst 出力は各文献を別々の括弧で囲む（(2004)(2015)）ため。
function Cite(cite)
  local cs = cite.citations
  if #cs < 2 then return nil end
  local parts = {}
  for _, c in ipairs(cs) do
    if c.mode ~= 'SuppressAuthor' then return nil end
    local s = '#cite(<' .. c.id .. '>, form: "year")'
    local suffix = pandoc.utils.stringify(c.suffix or {}):gsub('^[,%s]+', '')
    if suffix ~= '' then s = s .. ', ' .. suffix end
    -- 区切りを #[; ] にするのは、Typst が「; 」で隣接する引用をまとめて並べ替えるのを防ぐため
    table.insert(parts, s)
  end
  return pandoc.RawInline('typst', '(' .. table.concat(parts, '#[; ]') .. ')')
end
