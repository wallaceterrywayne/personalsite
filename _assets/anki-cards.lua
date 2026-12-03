local function side(blocks, cls)
  return pandoc.Div(blocks, pandoc.Attr("", {"anki-side", cls}))
end

local function build(el, front, back)
  local flip = el.classes:includes("flip")
  local content = { side(front, "anki-front") }
  if flip then
    table.insert(content, pandoc.RawBlock("html",
      '<details><summary></summary>'))
  end
  table.insert(content, side(back, "anki-back"))
  if flip then
    table.insert(content, pandoc.RawBlock("html", '</details>'))
  end
  el.classes:insert("anki-pair")
  el.content = content
  return el
end

function Div(el)
  if el.classes:includes("cloze-card") or el.classes:includes("io-card") then
    return build(el, el.content:clone(), el.content:clone())
  elseif el.classes:includes("basic-card") then
    local front, back, hit = {}, {}, false
    for _, b in ipairs(el.content) do
      if b.t == "HorizontalRule" and not hit then hit = true
      elseif hit then table.insert(back, b)
      else table.insert(front, b) end
    end
    return build(el, front, back)
  end
end