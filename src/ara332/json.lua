-- json.lua — codificador JSON mínimo (sem dependências externas).
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Codifica nil, booleanos, números, strings e tabelas. Tabelas com
-- chaves 1..n viram arrays; as demais viram objetos com as chaves
-- ordenadas (saída determinística).

local Json = {}

local function escapa(s)
  s = string.gsub(s, "\\", "\\\\")
  s = string.gsub(s, '"', '\\"')
  s = string.gsub(s, "\n", "\\n")
  s = string.gsub(s, "\r", "\\r")
  s = string.gsub(s, "\t", "\\t")
  return s
end

function Json.codifica(v)
  local t = type(v)
  if t == "nil" then
    return "null"
  elseif t == "boolean" then
    return v and "true" or "false"
  elseif t == "number" then
    if v == math.floor(v) and math.abs(v) < 1e15 then
      return string.format("%d", v)
    end
    return string.format("%.6f", v):gsub("(%..-)0+$", "%1"):gsub("%.$", "")
  elseif t == "string" then
    return '"' .. escapa(v) .. '"'
  elseif t == "table" then
    local n = #v
    local eh_array = n > 0
    if eh_array then
      for k in pairs(v) do
        if type(k) ~= "number" or k < 1 or k > n or k ~= math.floor(k) then
          eh_array = false
          break
        end
      end
    end
    if eh_array then
      local partes = {}
      for i = 1, n do partes[#partes + 1] = Json.codifica(v[i]) end
      return "[" .. table.concat(partes, ",") .. "]"
    end
    local chaves = {}
    for k in pairs(v) do chaves[#chaves + 1] = k end
    table.sort(chaves, function(a, b) return tostring(a) < tostring(b) end)
    local partes = {}
    for _, k in ipairs(chaves) do
      partes[#partes + 1] = '"' .. escapa(tostring(k)) .. '":' .. Json.codifica(v[k])
    end
    return "{" .. table.concat(partes, ",") .. "}"
  end
  return "null"
end

return Json
