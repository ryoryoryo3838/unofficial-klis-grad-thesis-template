-- @fig:xxx / @tbl:xxx / @sec:xxx / @eq:xxx を文献引用ではなく Typst の相互参照にする。
local prefixes = { fig = true, tbl = true, sec = true, eq = true }

function Cite(cite)
  local out = pandoc.List()
  for i, c in ipairs(cite.citations) do
    local prefix = c.id:match('^(%a+):')
    if not (prefix and prefixes[prefix]) then
      return nil
    end
    if i > 1 then out:insert(pandoc.Str('，')) end
    out:insert(pandoc.RawInline('typst', '#ref(<' .. c.id .. '>)'))
  end
  return out
end
