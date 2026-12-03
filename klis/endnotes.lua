-- metadata に `endnotes: true` があるとき、Markdown の脚注 [^1] を文末注に変換する。
-- 変換後の注は本文末尾（参考文献の前）に「注」としてまとめて出力される。
function Pandoc(doc)
  if not doc.meta.endnotes then
    return nil
  end
  return doc:walk {
    Note = function(note)
      local body = pandoc.write(pandoc.Pandoc(note.content), 'typst')
      body = body:gsub('%s+$', '')
      return pandoc.RawInline('typst', '#endnote[' .. body .. ']')
    end,
  }
end
