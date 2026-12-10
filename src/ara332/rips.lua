-- rips.lua — complexo de Vietoris–Rips a partir de uma nuvem de pontos.
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Um conjunto de pontos forma um simplexo quando todas as distâncias
-- entre os seus pontos são <= limiar (o complexo é o complexo de
-- cliques do grafo de proximidade). Vértices isolados (sem vizinhos
-- dentro do limiar) entram como simplexos de dimensão 0.

local Complexo = require "ara332.complexo"

local Rips = {}

-- pontos: lista de {x, y}; limiar: número.
-- Devolve o complexo (por_dim) e a lista de pontos usada.
function Rips.complexo(pontos, limiar)
  local n = #pontos
  local function dist(a, b)
    local dx = pontos[a][1] - pontos[b][1]
    local dy = pontos[a][2] - pontos[b][2]
    return math.sqrt(dx * dx + dy * dy)
  end
  local maximais = {}
  for i = 1, n do maximais[#maximais + 1] = {i} end
  for mascara = 1, (1 << n) - 1 do
    local s = {}
    for i = 1, n do
      if (mascara >> (i - 1)) & 1 == 1 then s[#s + 1] = i end
    end
    if #s >= 2 then
      local ok = true
      for i = 1, #s do
        for j = i + 1, #s do
          if dist(s[i], s[j]) > limiar + 1e-9 then ok = false end
        end
      end
      if ok then maximais[#maximais + 1] = s end
    end
  end
  -- mantém só os maximais (não contidos em outro)
  local function contem(a, b)
    local em_a = {}
    for _, v in ipairs(a) do em_a[v] = true end
    for _, v in ipairs(b) do
      if not em_a[v] then return false end
    end
    return true
  end
  local maxs = {}
  for i, s in ipairs(maximais) do
    local contido = false
    for j, t in ipairs(maximais) do
      if i ~= j and #t > #s and contem(t, s) then contido = true end
    end
    if not contido then maxs[#maxs + 1] = s end
  end
  return Complexo.fecho(maxs)
end

-- Analisa texto "x,y;x,y;..." e devolve a lista de pontos, ou nil + erro.
function Rips.analisa_pontos(texto)
  if not texto or texto == "" then return nil, "parâmetro pontos é obrigatório" end
  local pontos = {}
  for par in string.gmatch(texto, "[^;]+") do
    local x, y = string.match(par, "^%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*$")
    if not x or not y then
      return nil, "pontos deve ter o formato x,y;x,y;... (ex.: 0,0;1,0;0,1)"
    end
    pontos[#pontos + 1] = {tonumber(x), tonumber(y)}
  end
  if #pontos == 0 then return nil, "parâmetro pontos é obrigatório" end
  if #pontos > 12 then return nil, "no máximo 12 pontos" end
  return pontos
end

return Rips
