local svg_counter = 0

local function dirname(path)
  if not path then return nil end
  return path:match("^(.*)/[^/]+$") or "."
end

local function read_file(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local content = f:read("*a")
  f:close()
  return content
end

local function escape_attr(s)
  return s:gsub("&", "&amp;")
          :gsub('"', "&quot;")
          :gsub("<", "&lt;")
          :gsub(">", "&gt;")
end

local function find_svg(src)
  local candidates = { src }
  local doc_dir = dirname(quarto.doc.input_file)
  local out_dir = dirname(quarto.doc.output_file)
  if doc_dir then
    table.insert(candidates, doc_dir .. "/" .. src)
  end
  if out_dir then
    table.insert(candidates, out_dir .. "/" .. src)
  end
  for _, path in ipairs(candidates) do
    local content = read_file(path)
    if content then
      return content
    end
  end
  return nil
end

local function namespace_svg_ids(svg, prefix)
  local ids = {}
  for id in svg:gmatch('id="([^"]+)"') do
    ids[id] = true
  end
  for id in svg:gmatch("id='([^']+)'") do
    ids[id] = true
  end

  local id_list = {}
  for id, _ in pairs(ids) do
    table.insert(id_list, id)
  end
  table.sort(id_list, function(a, b) return #a > #b end)

  for _, id in ipairs(id_list) do
    local new_id = prefix .. "-" .. id
    local esc_id = id:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
    local esc_new = new_id:gsub("%%", "%%%%")
    svg = svg:gsub('id="' .. esc_id .. '"', 'id="' .. esc_new .. '"')
    svg = svg:gsub("id='" .. esc_id .. "'", "id='" .. esc_new .. "'")
    svg = svg:gsub("url%(#" .. esc_id .. "%)", "url(#" .. esc_new .. ")")
    svg = svg:gsub('href="#' .. esc_id .. '"', 'href="#' .. esc_new .. '"')
    svg = svg:gsub("href='#" .. esc_id .. "'", "href='#" .. esc_new .. "'")
  end
  return svg
end

function Image(el)
  if not quarto.doc.is_format("html") then
    return nil
  end

  local src = el.src
  if not src or not src:match("figure%-html/.*%.svg$") then
    return nil
  end
  if src:match("^https?://") or src:match("^//") then
    return nil
  end

  local svg = find_svg(src)
  if not svg then
    return nil
  end

  -- Strip XML declaration and DOCTYPE if present
  svg = svg:gsub("^%s*<%?xml[^>]*%?>%s*", "")
  svg = svg:gsub("^%s*<!DOCTYPE[^>]*>%s*", "")
  -- Unwrap CDATA inside <style> for cleaner HTML5 embedding
  svg = svg:gsub("<!%[CDATA%[(.-)%]%]>", "%1")
  -- Drop svglite textLength stretching so browser webfonts render with natural kerning
  svg = svg:gsub("%s+textLength='[^']*'", ""):gsub('%s+textLength="[^"]*"', "")
  svg = svg:gsub("%s+lengthAdjust='[^']*'", ""):gsub('%s+lengthAdjust="[^"]*"', "")

  svg_counter = svg_counter + 1
  local prefix = "qsvg" .. tostring(svg_counter)
  svg = namespace_svg_ids(svg, prefix)

  local alt = pandoc.utils.stringify(el.caption or {})
  local extra_attrs = ' class="img-fluid inline-svg" role="img"'
  if alt ~= "" then
    extra_attrs = extra_attrs .. ' aria-label="' .. escape_attr(alt) .. '"'
  end

  -- Inject classes/accessibility attrs onto root <svg ...> tag
  svg = svg:gsub("<svg%s", function()
    return "<svg" .. extra_attrs .. " "
  end, 1)

  return pandoc.RawInline("html", svg)
end
