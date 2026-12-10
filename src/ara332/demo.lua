-- demo.lua — demonstração determinística do ARA 332.
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Todos os números são calculados pelo código (não há valores fixos):
-- o bloco de demo do README é byte a byte igual a esta saída.

local Complexo = require "ara332.complexo"
local Homologia = require "ara332.homologia"
local Triangulacoes = require "ara332.triangulacoes"
local Rips = require "ara332.rips"

local Demo = {}

local function linha_euler(nome, rotulo, por_dim)
  return string.format("%s: V=%d, E=%d, F=%d, χ=%d",
    rotulo,
    Complexo.conta(por_dim, 0), Complexo.conta(por_dim, 1),
    Complexo.conta(por_dim, 2), Complexo.euler(por_dim))
end

local function linha_betti(nome, rotulo, por_dim)
  local b = Homologia.betti(por_dim, 3)
  return string.format("%s: b=(%d, %d, %d)", rotulo, b[1], b[2], b[3])
end

-- Devolve o texto completo da demonstração.
function Demo.texto()
  local partes = {}
  local function p(s) partes[#partes + 1] = s end

  p("ARA 332 — Topologia Computacional")
  p("A forma por trás dos buracos.")
  p("")
  p("== Característica de Euler ==")
  for _, nome in ipairs(Triangulacoes.nomes) do
    local entrada = Triangulacoes.catalogo[nome]
    p(linha_euler(nome, entrada[2], entrada[1]()))
  end
  p("")
  p("== Números de Betti (sobre GF(2)) ==")
  for _, nome in ipairs(Triangulacoes.nomes) do
    local entrada = Triangulacoes.catalogo[nome]
    p(linha_betti(nome, entrada[2], entrada[1]()))
  end
  p("")
  p("== Homologia e Euler ==")
  p("χ = b0 − b1 + b2 em cada superfície:")
  for _, nome in ipairs(Triangulacoes.nomes) do
    local entrada = Triangulacoes.catalogo[nome]
    local por_dim = entrada[1]()
    local b = Homologia.betti(por_dim, 3)
    local x = Complexo.euler(por_dim)
    p(string.format("  %s: %d = %d − %d + %d",
      entrada[2], x, b[1], b[2], b[3]))
  end
  p("")
  p("== Subdivisão baricêntrica ==")
  p("A subdivisão preserva a característica de Euler:")
  for _, nome in ipairs({"esfera", "toro"}) do
    local entrada = Triangulacoes.catalogo[nome]
    local por_dim = entrada[1]()
    local sub = Complexo.subdivisao(por_dim)
    p(string.format("  %s: χ=%d → χ=%d (V=%d, E=%d, F=%d)",
      entrada[2], Complexo.euler(por_dim), Complexo.euler(sub),
      Complexo.conta(sub, 0), Complexo.conta(sub, 1), Complexo.conta(sub, 2)))
  end
  p("")
  p("== Vietoris–Rips ==")
  local tri = Rips.complexo({{0, 0}, {1, 0}, {0, 1}}, 1.5)
  local btri = Homologia.betti(tri, 3)
  p(string.format("3 pontos (0,0),(1,0),(0,1), limiar 1.5: V=%d, E=%d, F=%d, χ=%d, b=(%d, %d, %d)",
    Complexo.conta(tri, 0), Complexo.conta(tri, 1), Complexo.conta(tri, 2),
    Complexo.euler(tri), btri[1], btri[2], btri[3]))
  local quad = Rips.complexo({{0, 0}, {1, 0}, {1, 1}, {0, 1}}, 1.1)
  local bquad = Homologia.betti(quad, 3)
  p(string.format("4 pontos do quadrado, limiar 1.1: V=%d, E=%d, χ=%d, b=(%d, %d, %d)",
    Complexo.conta(quad, 0), Complexo.conta(quad, 1),
    Complexo.euler(quad), bquad[1], bquad[2], bquad[3]))
  local quad15 = Rips.complexo({{0, 0}, {1, 0}, {1, 1}, {0, 1}}, 1.5)
  local bquad15 = Homologia.betti(quad15, 3)
  p(string.format("4 pontos do quadrado, limiar 1.5: V=%d, E=%d, F=%d, T=%d, χ=%d, b=(%d, %d, %d)",
    Complexo.conta(quad15, 0), Complexo.conta(quad15, 1),
    Complexo.conta(quad15, 2), Complexo.conta(quad15, 3),
    Complexo.euler(quad15), bquad15[1], bquad15[2], bquad15[3]))
  p("")
  p("== Grafo dual ==")
  local toro = Triangulacoes.toro()
  local adj = Complexo.grafo_dual(toro)
  local graus = {}
  for _, viz in ipairs(adj) do graus[#graus + 1] = #viz end
  table.sort(graus)
  p(string.format("toro: %d triângulos, cada um com %d vizinhos no grafo dual",
    #adj, graus[1]))
  local esfera = Triangulacoes.esfera()
  local link = Complexo.link(esfera, 1)
  p(string.format("link do vértice 1 no tetraedro: V=%d, E=%d (um triângulo)",
    Complexo.conta(link, 0), Complexo.conta(link, 1)))
  return table.concat(partes, "\n") .. "\n"
end

-- Imprime a demonstração na saída padrão.
function Demo.mostra()
  io.write(Demo.texto())
end

return Demo
