-- complexo.lua — complexos simpliciais: fecho, Euler, link, estrela,
-- componentes conexas (union-find), grafo dual e subdivisão baricêntrica.
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Um complexo é uma tabela por_dim[dim] = mapa chave -> simplexo, onde um
-- simplexo é uma lista ordenada de vértices (inteiros >= 1) e a chave é a
-- lista separada por vírgulas. Todo complexo é fechado por faces.

local Complexo = {}

-- Chave canônica de um simplexo (lista de vértices).
function Complexo.chave(s)
  return table.concat(s, ",")
end

-- Cópia ordenada de uma lista de vértices.
function Complexo.ordena(s)
  local c = {}
  for i, v in ipairs(s) do c[i] = v end
  table.sort(c)
  return c
end

-- Fecho: a partir dos simplexos maximais, gera todas as faces.
-- Devolve por_dim[dim] = mapa chave -> simplexo.
function Complexo.fecho(maximais)
  local por_dim = {}
  local function adiciona(s)
    s = Complexo.ordena(s)
    if #s == 0 then return end
    local d = #s - 1
    por_dim[d] = por_dim[d] or {}
    local k = Complexo.chave(s)
    if por_dim[d][k] then return end
    por_dim[d][k] = s
    for i = 1, #s do
      local f = {}
      for j = 1, #s do
        if j ~= i then f[#f + 1] = s[j] end
      end
      if #f > 0 then adiciona(f) end
    end
  end
  for _, m in ipairs(maximais) do adiciona(m) end
  return por_dim
end

-- Número de simplexos de dimensão d.
function Complexo.conta(por_dim, d)
  local t = por_dim[d]
  if not t then return 0 end
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

-- Lista ordenada (por chave) dos simplexos de dimensão d.
function Complexo.lista(por_dim, d)
  local t = por_dim[d] or {}
  local out = {}
  for _, s in pairs(t) do out[#out + 1] = s end
  table.sort(out, function(a, b) return Complexo.chave(a) < Complexo.chave(b) end)
  return out
end

-- Maior dimensão presente no complexo (-1 se vazio).
function Complexo.dim_maxima(por_dim)
  local m = -1
  for d in pairs(por_dim) do
    if d > m then m = d end
  end
  return m
end

-- Característica de Euler: chi = V - E + F - T + ...
function Complexo.euler(por_dim)
  local x = 0
  for d = 0, Complexo.dim_maxima(por_dim) do
    local n = Complexo.conta(por_dim, d)
    if d % 2 == 0 then x = x + n else x = x - n end
  end
  return x
end

-- Estrela de um vértice: todos os simplexos que contêm v.
function Complexo.estrela(por_dim, v)
  local out = {}
  for d = 0, Complexo.dim_maxima(por_dim) do
    for _, s in ipairs(Complexo.lista(por_dim, d)) do
      for _, x in ipairs(s) do
        if x == v then out[#out + 1] = s; break end
      end
    end
  end
  return out
end

-- Link de um vértice: faces dos simplexos da estrela que não contêm v.
-- Devolve um complexo (por_dim) com os vértices originais.
function Complexo.link(por_dim, v)
  local faces = {}
  for _, s in ipairs(Complexo.estrela(por_dim, v)) do
    local f = {}
    for _, x in ipairs(s) do
      if x ~= v then f[#f + 1] = x end
    end
    if #f > 0 then faces[#faces + 1] = f end
  end
  return Complexo.fecho(faces)
end

-- Número de componentes conexas, por union-find sobre as arestas.
function Complexo.componentes(por_dim)
  local pai = {}
  local function raiz(v)
    if not pai[v] then pai[v] = v end
    while pai[v] ~= v do pai[v] = pai[pai[v]]; v = pai[v] end
    return v
  end
  local function une(a, b)
    a, b = raiz(a), raiz(b)
    if a ~= b then pai[a] = b end
  end
  for _, e in ipairs(Complexo.lista(por_dim, 1)) do une(e[1], e[2]) end
  local raizes = {}
  for _, v in ipairs(Complexo.lista(por_dim, 0)) do raizes[raiz(v[1])] = true end
  local n = 0
  for _ in pairs(raizes) do n = n + 1 end
  return n
end

-- Para cada aresta, quantos triângulos a contêm.
-- (Variedade fechada 2D: exatamente 2; com bordo: 1 ou 2.)
function Complexo.arestas_em_triangulos(por_dim)
  local cont = {}
  for _, t in ipairs(Complexo.lista(por_dim, 2)) do
    for i = 1, 3 do
      for j = i + 1, 3 do
        local e = Complexo.chave({t[i], t[j]})
        cont[e] = (cont[e] or 0) + 1
      end
    end
  end
  return cont
end

-- Grafo dual de um complexo 2D: nós = triângulos (índices na lista
-- ordenada), arestas = pares de triângulos que compartilham uma aresta.
-- Devolve a lista de adjacência (tabela índice -> lista de índices).
function Complexo.grafo_dual(por_dim)
  local tris = Complexo.lista(por_dim, 2)
  local por_aresta = {}
  for i, t in ipairs(tris) do
    for a = 1, 3 do
      for b = a + 1, 3 do
        local e = Complexo.chave({t[a], t[b]})
        por_aresta[e] = por_aresta[e] or {}
        por_aresta[e][#por_aresta[e] + 1] = i
      end
    end
  end
  local adj = {}
  for i = 1, #tris do adj[i] = {} end
  for _, ns in pairs(por_aresta) do
    if #ns == 2 then
      adj[ns[1]][#adj[ns[1]] + 1] = ns[2]
      adj[ns[2]][#adj[ns[2]] + 1] = ns[1]
    end
  end
  for i = 1, #tris do table.sort(adj[i]) end
  return adj, tris
end

-- Subdivisão baricêntrica: os vértices novos são os simplexos do complexo
-- original; um simplexo novo é uma cadeia de simplexos originais totalmente
-- ordenada por inclusão. A característica de Euler é invariante.
function Complexo.subdivisao(por_dim)
  local todos = {}
  for d = 0, Complexo.dim_maxima(por_dim) do
    for _, s in ipairs(Complexo.lista(por_dim, d)) do todos[#todos + 1] = s end
  end
  local function subconjunto_proprio(a, b)
    if #a >= #b then return false end
    local em_b = {}
    for _, v in ipairs(b) do em_b[v] = true end
    for _, v in ipairs(a) do
      if not em_b[v] then return false end
    end
    return true
  end
  local cadeias = {}
  local vistos = {}
  local function estende(cadeia)
    local k = table.concat(cadeia, ";")
    if not vistos[k] then
      vistos[k] = true
      cadeias[#cadeias + 1] = cadeia
    end
    local ultimo = todos[cadeia[#cadeia]]
    for i, s in ipairs(todos) do
      if subconjunto_proprio(ultimo, s) then
        local nova = {}
        for _, x in ipairs(cadeia) do nova[#nova + 1] = x end
        nova[#nova + 1] = i
        estende(nova)
      end
    end
  end
  for i in ipairs(todos) do estende({i}) end
  return Complexo.fecho(cadeias)
end

return Complexo
