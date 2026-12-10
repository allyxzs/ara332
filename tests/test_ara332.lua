-- Testes do ARA 332 — Topologia Computacional.
-- Rode na raiz do projeto: lua tests/test_ara332.lua  (ou: make test)
-- Sai com código 1 se algum teste falhar.

package.path = "src/?.lua;" .. package.path

local Complexo = require "ara332.complexo"
local Homologia = require "ara332.homologia"
local Triangulacoes = require "ara332.triangulacoes"
local Rips = require "ara332.rips"
local Json = require "ara332.json"
local Web = require "ara332.web"
local Demo = require "ara332.demo"

local total, passou = 0, 0
local falhas = {}

local function teste(nome, cond, detalhe)
  total = total + 1
  if cond then
    passou = passou + 1
  else
    falhas[#falhas + 1] = nome .. (detalhe and (" (" .. detalhe .. ")") or "")
    print("FALHOU: " .. nome .. (detalhe and (" — " .. detalhe) or ""))
  end
end

local function eq(a, b, nome)
  teste(nome, a == b, "obteve " .. tostring(a) .. ", esperava " .. tostring(b))
end

local function eq_tab(a, b, nome)
  local ok = #a == #b
  if ok then
    for i = 1, #a do
      if a[i] ~= b[i] then ok = false end
    end
  end
  teste(nome, ok, "obteve (" .. table.concat(a, ",") .. "), esperava (" .. table.concat(b, ",") .. ")")
end

-- Busca literal (sem padrões Lua): "[" e "(" são texto, não mágica.
local function contem(texto, pedaco)
  return string.find(texto, pedaco, 1, true) ~= nil
end

local function resumo(nome)
  local por_dim = Triangulacoes.por_nome(nome)
  local b = Homologia.betti(por_dim, 3)
  return {
    v = Complexo.conta(por_dim, 0),
    e = Complexo.conta(por_dim, 1),
    f = Complexo.conta(por_dim, 2),
    chi = Complexo.euler(por_dim),
    b0 = b[1], b1 = b[2], b2 = b[3],
    b0uf = Complexo.componentes(por_dim),
    chi_betti = Homologia.euler_via_betti(por_dim, 3),
  }
end

-- ---------- Característica de Euler ----------

local esp = resumo("esfera")
eq(esp.v, 4, "esfera: V = 4")
eq(esp.e, 6, "esfera: E = 6")
eq(esp.f, 4, "esfera: F = 4")
eq(esp.chi, 2, "esfera: chi = 2")

local tor = resumo("toro")
eq(tor.v, 9, "toro: V = 9")
eq(tor.e, 27, "toro: E = 27")
eq(tor.f, 18, "toro: F = 18")
eq(tor.chi, 0, "toro: chi = 0")

local kle = resumo("klein")
eq(kle.v, 9, "klein: V = 9")
eq(kle.e, 27, "klein: E = 27")
eq(kle.f, 18, "klein: F = 18")
eq(kle.chi, 0, "klein: chi = 0")

local rp = resumo("projetivo")
eq(rp.v, 6, "projetivo: V = 6")
eq(rp.e, 15, "projetivo: E = 15")
eq(rp.f, 10, "projetivo: F = 10")
eq(rp.chi, 1, "projetivo: chi = 1")

local mob = resumo("mobius")
eq(mob.v, 6, "mobius: V = 6")
eq(mob.e, 12, "mobius: E = 12")
eq(mob.f, 6, "mobius: F = 6")
eq(mob.chi, 0, "mobius: chi = 0")

local dis = resumo("disco")
eq(dis.v, 3, "disco: V = 3")
eq(dis.e, 3, "disco: E = 3")
eq(dis.f, 1, "disco: F = 1")
eq(dis.chi, 1, "disco: chi = 1")

-- ---------- Números de Betti (GF(2)) ----------

eq_tab({esp.b0, esp.b1, esp.b2}, {1, 0, 1}, "esfera: b = (1,0,1)")
eq_tab({tor.b0, tor.b1, tor.b2}, {1, 2, 1}, "toro: b = (1,2,1)")
eq_tab({kle.b0, kle.b1, kle.b2}, {1, 2, 1}, "klein: b = (1,2,1) sobre GF(2)")
eq_tab({rp.b0, rp.b1, rp.b2}, {1, 1, 1}, "projetivo: b = (1,1,1)")
eq_tab({mob.b0, mob.b1, mob.b2}, {1, 1, 0}, "mobius: b = (1,1,0)")
eq_tab({dis.b0, dis.b1, dis.b2}, {1, 0, 0}, "disco: b = (1,0,0)")

-- b0 por union-find coincide com b0 da homologia
for _, nome in ipairs({"esfera", "toro", "klein", "projetivo", "mobius", "disco"}) do
  local r = resumo(nome)
  eq(r.b0uf, r.b0, nome .. ": b0 por union-find = b0 da homologia")
end

-- Euler via Betti coincide com Euler via contagem
for _, nome in ipairs({"esfera", "toro", "klein", "projetivo", "mobius", "disco"}) do
  local r = resumo(nome)
  eq(r.chi_betti, r.chi, nome .. ": chi via Betti = chi via contagem")
end

-- ---------- Variedades fechadas ----------

local function fechada(nome)
  local por_dim = Triangulacoes.por_nome(nome)
  local cont = Complexo.arestas_em_triangulos(por_dim)
  for _, c in pairs(cont) do
    if c ~= 2 then return false end
  end
  return true
end

teste("esfera é variedade fechada (cada aresta em 2 triângulos)", fechada("esfera"))
teste("toro é variedade fechada", fechada("toro"))
teste("klein é variedade fechada", fechada("klein"))
teste("projetivo é variedade fechada", fechada("projetivo"))

local cont_mob = Complexo.arestas_em_triangulos(Triangulacoes.por_nome("mobius"))
local n_bordo = 0
for _, c in pairs(cont_mob) do if c == 1 then n_bordo = n_bordo + 1 end end
eq(n_bordo, 6, "mobius tem 6 arestas de bordo (um ciclo)")

-- ---------- Link e estrela ----------

local link1 = Complexo.link(Triangulacoes.por_nome("esfera"), 1)
eq(Complexo.conta(link1, 0), 3, "link do vértice 1 no tetraedro tem 3 vértices")
eq(Complexo.conta(link1, 1), 3, "link do vértice 1 no tetraedro tem 3 arestas")

local estrela1 = Complexo.estrela(Triangulacoes.por_nome("esfera"), 1)
eq(#estrela1, 7, "estrela do vértice 1 no tetraedro tem 7 simplexos")

local link_toro = Complexo.link(Triangulacoes.por_nome("toro"), 1)
eq(Complexo.conta(link_toro, 0), 6, "link de um vértice do toro tem 6 vértices (hexágono)")
eq(Complexo.conta(link_toro, 1), 6, "link de um vértice do toro tem 6 arestas")

-- ---------- Subdivisão baricêntrica ----------

local sub_esp = Complexo.subdivisao(Triangulacoes.por_nome("esfera"))
eq(Complexo.euler(sub_esp), 2, "subdivisão da esfera preserva chi = 2")
eq(Complexo.conta(sub_esp, 0), 14, "subdivisão da esfera tem 14 vértices")
eq(Complexo.conta(sub_esp, 1), 36, "subdivisão da esfera tem 36 arestas")
eq(Complexo.conta(sub_esp, 2), 24, "subdivisão da esfera tem 24 faces")

local sub_toro = Complexo.subdivisao(Triangulacoes.por_nome("toro"))
eq(Complexo.euler(sub_toro), 0, "subdivisão do toro preserva chi = 0")
eq(Complexo.conta(sub_toro, 0), 54, "subdivisão do toro tem 54 vértices")

local sub_mob = Complexo.subdivisao(Triangulacoes.por_nome("mobius"))
eq(Complexo.euler(sub_mob), 0, "subdivisão da faixa de Möbius preserva chi = 0")

-- ---------- Grafo dual ----------

local adj_toro = Complexo.grafo_dual(Triangulacoes.por_nome("toro"))
eq(#adj_toro, 18, "grafo dual do toro tem 18 nós")
local todos_grau3 = true
for _, viz in ipairs(adj_toro) do
  if #viz ~= 3 then todos_grau3 = false end
end
teste("cada triângulo do toro tem 3 vizinhos no dual", todos_grau3)

local adj_esp = Complexo.grafo_dual(Triangulacoes.por_nome("esfera"))
eq(#adj_esp, 4, "grafo dual do tetraedro tem 4 nós (K4)")

-- ---------- Vietoris–Rips ----------

local function rips_resumo(pontos, limiar)
  local por_dim = Rips.complexo(pontos, limiar)
  local b = Homologia.betti(por_dim, 3)
  return {
    v = Complexo.conta(por_dim, 0),
    e = Complexo.conta(por_dim, 1),
    f = Complexo.conta(por_dim, 2),
    t = Complexo.conta(por_dim, 3),
    chi = Complexo.euler(por_dim),
    b0 = b[1], b1 = b[2], b2 = b[3],
  }
end

local r1 = rips_resumo({{0, 0}, {1, 0}, {0, 1}}, 1.5)
eq_tab({r1.v, r1.e, r1.f, r1.chi}, {3, 3, 1, 1}, "rips triângulo 1.5: V=3 E=3 F=1 chi=1")
eq_tab({r1.b0, r1.b1, r1.b2}, {1, 0, 0}, "rips triângulo 1.5: b=(1,0,0)")

local r2 = rips_resumo({{0, 0}, {1, 0}, {0, 1}}, 0.9)
eq_tab({r2.v, r2.e, r2.chi, r2.b0}, {3, 0, 3, 3}, "rips triângulo 0.9: 3 vértices isolados")

local r3 = rips_resumo({{0, 0}, {1, 0}, {1, 1}, {0, 1}}, 1.1)
eq_tab({r3.v, r3.e, r3.f, r3.chi}, {4, 4, 0, 0}, "rips quadrado 1.1: ciclo de 4 arestas")
eq_tab({r3.b0, r3.b1, r3.b2}, {1, 1, 0}, "rips quadrado 1.1: b=(1,1,0)")

local r4 = rips_resumo({{0, 0}, {1, 0}, {1, 1}, {0, 1}}, 1.5)
eq_tab({r4.v, r4.e, r4.f, r4.t, r4.chi}, {4, 6, 4, 1, 1}, "rips quadrado 1.5: tetraedro sólido")
eq_tab({r4.b0, r4.b1, r4.b2}, {1, 0, 0}, "rips quadrado 1.5: b=(1,0,0)")

local pts, msg = Rips.analisa_pontos("0,0;1,0;0,1")
eq(#pts, 3, "analisa_pontos aceita 3 pontos")
teste("analisa_pontos rejeita texto inválido", Rips.analisa_pontos("abc") == nil)
teste("analisa_pontos rejeita texto vazio", Rips.analisa_pontos("") == nil)

-- ---------- JSON ----------

eq(Json.codifica({a = 1, b = "x"}), '{"a":1,"b":"x"}', "json: objeto simples")
eq(Json.codifica({1, 2, 3}), "[1,2,3]", "json: array simples")
eq(Json.codifica({betti = {1, 2, 1}}), '{"betti":[1,2,1]}', "json: objeto com array")
eq(Json.codifica(nil), "null", "json: nil vira null")
eq(Json.codifica(true), "true", "json: booleano true")
eq(Json.codifica("a\"b"), '"a\\"b"', "json: escapa aspas")

-- ---------- Web (despachante, sem socket) ----------

local function get(caminho, query)
  return Web.responder("GET", caminho, query)
end

local st, ct, corpo = get("/", nil)
eq(st, 200, "GET / retorna 200")
teste("GET / é HTML", string.find(ct, "text/html") ~= nil)
teste("página inicial menciona ARA 332", string.find(corpo, "ARA 332") ~= nil)

st, ct, corpo = get("/api/euler", "complexo=toro")
eq(st, 200, "GET /api/euler?toro retorna 200")
teste("API euler do toro: chi=0", string.find(corpo, '"euler":0') ~= nil)
teste("API euler do toro: 9 vértices", string.find(corpo, '"vertices":9') ~= nil)

st, _, corpo = get("/api/betti", "complexo=klein")
eq(st, 200, "GET /api/betti?klein retorna 200")
teste("API betti da klein: b=(1,2,1)", contem(corpo, '"betti":[1,2,1]'))

st, _, corpo = get("/api/betti", "complexo=esfera")
teste("API betti da esfera: b=(1,0,1)", contem(corpo, '"betti":[1,0,1]'))

st, _, _ = get("/api/euler", nil)
eq(st, 400, "GET /api/euler sem complexo retorna 400")
st, _, _ = get("/api/euler", "complexo=inexistente")
eq(st, 400, "GET /api/euler com complexo inválido retorna 400")

st, _, corpo = get("/api/rips", "pontos=0,0;1,0;0,1&limiar=1.5")
eq(st, 200, "GET /api/rips retorna 200")
teste("API rips: euler=1", string.find(corpo, '"euler":1') ~= nil)
teste("API rips: 3 pontos", string.find(corpo, '"pontos":3') ~= nil)

st, _, _ = get("/api/rips", "pontos=0,0;1,0&limiar=abc")
eq(st, 400, "GET /api/rips com limiar inválido retorna 400")
st, _, _ = get("/api/rips", nil)
eq(st, 400, "GET /api/rips sem parâmetros retorna 400")

st, ct, corpo = get("/api/complexo.svg", nil)
eq(st, 200, "GET /api/complexo.svg retorna 200")
teste("complexo.svg é SVG", string.find(ct, "image/svg") ~= nil)
teste("SVG menciona a esfera", string.find(corpo, "Esfera") ~= nil)
teste("SVG tem 4 vértices", string.find(corpo, ">4<") ~= nil)

st, _, _ = get("/api/inexistente", nil)
eq(st, 404, "rota desconhecida retorna 404")
st, _, _ = Web.responder("POST", "/", nil)
eq(st, 405, "POST retorna 405")

-- ---------- CLI ----------

local lua = os.getenv("LUA_BIN") or "lua"
local function roda(cmd)
  local h = io.popen(lua .. " src/main.lua " .. cmd .. " 2>&1")
  local out = h:read("*a")
  local ok, _, code = h:close()
  return out, code
end

local out, code = roda("--version")
eq(out, "ARA 332 1.0.0\n", "CLI --version imprime ARA 332 1.0.0")
eq(code, 0, "CLI --version sai com código 0")

local d1 = roda("demo")
local d2 = roda("demo")
eq(d1, d2, "demo é determinística")
teste("demo menciona a garrafa de Klein", string.find(d1, "garrafa de Klein") ~= nil)
teste("demo mostra chi do toro = 0", string.find(d1, "toro T²: V=9, E=27, F=18, χ=0") ~= nil)
teste("demo mostra Betti da klein = (1, 2, 1)", contem(d1, "garrafa de Klein: b=(1, 2, 1)"))

local _, code_inv = roda("comando-invalido")
teste("comando inválido sai com código diferente de 0", code_inv ~= 0)
local _, code_sem = roda("")
teste("sem comando sai com código diferente de 0", code_sem ~= 0)
local out_euler = roda("euler toro")
teste("CLI euler toro", string.find(out_euler, "χ = 0") ~= nil)
local out_rips = roda('rips "0,0;1,0;0,1" 1.5')
teste("CLI rips", string.find(out_rips, "Característica de Euler: 1") ~= nil)

-- ---------- Demo e README ----------

local readme = io.open("README.md", "r")
if readme then
  local conteudo = readme:read("*a")
  readme:close()
  local bloco = string.match(conteudo, "```text\n(.-)```")
  teste("README tem bloco de demo em ```text", bloco ~= nil)
  if bloco then
    eq(bloco, Demo.texto(), "bloco de demo do README é igual à saída real")
  end
else
  teste("README.md existe", false)
end

-- ---------- SVG gerado ----------

local svg = Triangulacoes.svg_tetraedro()
teste("svg_tetraedro começa com <svg", string.find(svg, "^<svg") ~= nil)
teste("svg_tetraedro termina com </svg>", string.find(svg, "</svg>%s*$") ~= nil)
teste("svg_tetraedro tem 4 polígonos", select(2, string.gsub(svg, "<polygon", "")) == 4)

-- ---------- Resumo ----------

print(string.format("\n%d/%d testes passaram", passou, total))
if #falhas > 0 then
  print("Falhas:")
  for _, f in ipairs(falhas) do print("  - " .. f) end
  os.exit(1)
end
