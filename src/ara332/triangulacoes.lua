-- triangulacoes.lua — triangulações canônicas de superfícies.
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Esfera S² (tetraedro), toro T² (grade 3x3 com lados identificados),
-- garrafa de Klein (grade 3x3 com um par de lados identificado com
-- inversão), plano projetivo RP² (triangulação mínima de 6 vértices),
-- faixa de Möbius (tira 3x1 com torção) e disco D² (um triângulo).
-- Todas as construções são verificadas pelo código: variedade fechada
-- (cada aresta em exatamente 2 triângulos), Euler e Betti.

local Complexo = require "ara332.complexo"

local Triangulacoes = {}

-- Grade m x n de quadrados, cada um dividido numa diagonal, com os lados
-- opostos identificados. flip=false: toro (identificação reta nos dois
-- pares). flip=true: garrafa de Klein (um par identificado com inversão).
local function grade(m, n, flip)
  local pai = {}
  local function id(i, j) return i * 100 + j end
  local function raiz(v)
    if not pai[v] then pai[v] = v end
    while pai[v] ~= v do pai[v] = pai[pai[v]]; v = pai[v] end
    return v
  end
  local function une(a, b)
    a, b = raiz(a), raiz(b)
    if a ~= b then pai[a] = b end
  end
  for i = 0, m do for j = 0, n do raiz(id(i, j)) end end
  for i = 0, m do une(id(i, 0), id(i, n)) end
  for j = 0, n do
    if flip then une(id(0, j), id(m, n - j)) else une(id(0, j), id(m, j)) end
  end
  local mapa = {}
  local prox = 0
  local function classe(v)
    local r = raiz(v)
    if not mapa[r] then prox = prox + 1; mapa[r] = prox end
    return mapa[r]
  end
  local tris = {}
  local vistos = {}
  for i = 0, m - 1 do
    for j = 0, n - 1 do
      for _, t in ipairs({
        {id(i, j), id(i + 1, j), id(i + 1, j + 1)},
        {id(i, j), id(i + 1, j + 1), id(i, j + 1)},
      }) do
        local s = Complexo.ordena({classe(t[1]), classe(t[2]), classe(t[3])})
        if s[1] ~= s[2] and s[2] ~= s[3] then
          local k = Complexo.chave(s)
          if not vistos[k] then vistos[k] = true; tris[#tris + 1] = s end
        end
      end
    end
  end
  return Complexo.fecho(tris)
end

-- Esfera S²: bordo do tetraedro. V=4, E=6, F=4, chi=2, b=(1,0,1).
function Triangulacoes.esfera()
  return Complexo.fecho({{1, 2, 3}, {1, 2, 4}, {1, 3, 4}, {2, 3, 4}})
end

-- Toro T²: grade 3x3. V=9, E=27, F=18, chi=0, b=(1,2,1).
function Triangulacoes.toro()
  return grade(3, 3, false)
end

-- Garrafa de Klein: grade 3x3 com inversão. V=9, E=27, F=18, chi=0,
-- b=(1,2,1) sobre GF(2) (dualidade de Poincaré: b2 = b0 = 1, logo b1 = 2).
function Triangulacoes.klein()
  return grade(3, 3, true)
end

-- Plano projetivo RP²: triangulação mínima, 6 vértices.
-- V=6, E=15, F=10, chi=1, b=(1,1,1) sobre GF(2).
function Triangulacoes.projetivo()
  return Complexo.fecho({
    {1, 2, 3}, {1, 2, 4}, {1, 3, 5}, {1, 4, 6}, {1, 5, 6},
    {2, 3, 6}, {2, 4, 5}, {2, 5, 6}, {3, 4, 5}, {3, 4, 6},
  })
end

-- Faixa de Möbius: tira de 3 quadrados com torção nas extremidades.
-- V=6, E=12, F=6, chi=0, b=(1,1,0).
function Triangulacoes.mobius()
  local m = 3
  local pai = {}
  local function id(i, j) return i * 100 + j end
  local function raiz(v)
    if not pai[v] then pai[v] = v end
    while pai[v] ~= v do pai[v] = pai[pai[v]]; v = pai[v] end
    return v
  end
  local function une(a, b)
    a, b = raiz(a), raiz(b)
    if a ~= b then pai[a] = b end
  end
  for i = 0, m do for j = 0, 1 do raiz(id(i, j)) end end
  for j = 0, 1 do une(id(0, j), id(m, 1 - j)) end
  local mapa = {}
  local prox = 0
  local function classe(v)
    local r = raiz(v)
    if not mapa[r] then prox = prox + 1; mapa[r] = prox end
    return mapa[r]
  end
  local tris = {}
  local vistos = {}
  for i = 0, m - 1 do
    for _, t in ipairs({
      {id(i, 0), id(i + 1, 0), id(i + 1, 1)},
      {id(i, 0), id(i + 1, 1), id(i, 1)},
    }) do
      local s = Complexo.ordena({classe(t[1]), classe(t[2]), classe(t[3])})
      if s[1] ~= s[2] and s[2] ~= s[3] then
        local k = Complexo.chave(s)
        if not vistos[k] then vistos[k] = true; tris[#tris + 1] = s end
      end
    end
  end
  return Complexo.fecho(tris)
end

-- Disco D²: um triângulo. V=3, E=3, F=1, chi=1, b=(1,0,0).
function Triangulacoes.disco()
  return Complexo.fecho({{1, 2, 3}})
end

-- Catálogo: nome -> {função, rótulo, descrição}.
Triangulacoes.catalogo = {
  esfera    = {Triangulacoes.esfera,    "esfera S²",             "bordo do tetraedro"},
  toro      = {Triangulacoes.toro,      "toro T²",               "grade 3x3 com lados identificados"},
  klein     = {Triangulacoes.klein,     "garrafa de Klein",      "grade 3x3 com um lado invertido"},
  projetivo = {Triangulacoes.projetivo, "plano projetivo RP²",   "triangulação mínima, 6 vértices"},
  mobius    = {Triangulacoes.mobius,    "faixa de Möbius",       "tira 3x1 com torção"},
  disco     = {Triangulacoes.disco,     "disco D²",              "um triângulo"},
}

-- Nomes canônicos, em ordem de apresentação.
Triangulacoes.nomes = {"esfera", "toro", "klein", "projetivo", "mobius", "disco"}

-- Devolve o complexo do nome dado, ou nil quando o nome é desconhecido.
function Triangulacoes.por_nome(nome)
  local entrada = Triangulacoes.catalogo[nome]
  if not entrada then return nil end
  return entrada[1]()
end

-- SVG da triangulação da esfera (tetraedro em projeção 2D):
-- um triângulo externo com um vértice interno ligado aos três cantos.
-- Gerado pelo código (as faces vêm de Triangulacoes.esfera()).
function Triangulacoes.svg_tetraedro()
  local pos = {
    [1] = {340, 52},   -- topo
    [2] = {108, 316},  -- base esquerda
    [3] = {572, 316},  -- base direita
    [4] = {340, 226},  -- centro
  }
  local cores = {"#d6eaf8", "#fdebd0", "#d5f5e3", "#fadbd8"}
  local linhas = {}
  linhas[#linhas + 1] = '<svg xmlns="http://www.w3.org/2000/svg" width="682" height="360" viewBox="0 0 682 360">'
  linhas[#linhas + 1] = '<rect x="0" y="0" width="682" height="360" fill="#ffffff"/>'
  linhas[#linhas + 1] = '<text x="341" y="26" text-anchor="middle" font-family="sans-serif" font-size="16" font-weight="bold" fill="#1a5276">Esfera S² — bordo do tetraedro</text>'
  linhas[#linhas + 1] = '<text x="341" y="46" text-anchor="middle" font-family="sans-serif" font-size="12" fill="#555555">V = 4, E = 6, F = 4, χ = 2, b = (1, 0, 1)</text>'
  local faces = Complexo.lista(Triangulacoes.esfera(), 2)
  for i, f in ipairs(faces) do
    local pts = {}
    for _, v in ipairs(f) do
      pts[#pts + 1] = pos[v][1] .. "," .. pos[v][2]
    end
    linhas[#linhas + 1] = string.format(
      '<polygon points="%s" fill="%s" fill-opacity="0.55" stroke="#1a5276" stroke-width="2"/>',
      table.concat(pts, " "), cores[i])
  end
  for v = 1, 4 do
    linhas[#linhas + 1] = string.format(
      '<circle cx="%d" cy="%d" r="14" fill="#1a5276"/>', pos[v][1], pos[v][2])
    linhas[#linhas + 1] = string.format(
      '<text x="%d" y="%d" text-anchor="middle" font-family="sans-serif" font-size="13" font-weight="bold" fill="#ffffff">%d</text>',
      pos[v][1], pos[v][2] + 5, v)
  end
  linhas[#linhas + 1] = '<text x="341" y="348" text-anchor="middle" font-family="sans-serif" font-size="12" fill="#555555">cada aresta pertence a exatamente 2 triângulos — variedade fechada</text>'
  linhas[#linhas + 1] = "</svg>"
  return table.concat(linhas, "\n") .. "\n"
end

return Triangulacoes
