-- web.lua — API HTTP do ARA 332 e servidor com `nc` (netcat).
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Lua não tem sockets na stdlib, então o `serve` usa o `nc` (presente
-- no Ubuntu por padrão) como ouvinte TCP: um único `nc -l -k` fica
-- ouvindo sempre, escreve todas as requisições num arquivo (que o Lua
-- lê por offset) e lê as respostas de um FIFO que o Lua mantém aberto.
-- O núcleo matemático continua 100% Lua puro e o despachante
-- responder() é testável sem socket.
--
-- Rotas: / /api/euler /api/betti /api/rips /api/complexo.svg
-- Contrato: 400 sem parâmetro ou com parâmetro inválido, 404 rota
-- desconhecida, 405 não-GET.

local Complexo = require "ara332.complexo"
local Homologia = require "ara332.homologia"
local Triangulacoes = require "ara332.triangulacoes"
local Rips = require "ara332.rips"
local Json = require "ara332.json"

local Web = {}

local STATUS_TEXTO = {
  [200] = "OK",
  [400] = "Bad Request",
  [404] = "Not Found",
  [405] = "Method Not Allowed",
}

-- Decodifica um valor de query string (%XX e +).
local function decodifica_url(s)
  s = string.gsub(s, "+", " ")
  s = string.gsub(s, "%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
  return s
end

-- Extrai os parâmetros da query string para uma tabela.
local function parametros(query)
  local p = {}
  if not query or query == "" then return p end
  for par in string.gmatch(query, "[^&]+") do
    local k, v = string.match(par, "^([^=]*)=?(.*)$")
    p[decodifica_url(k)] = decodifica_url(v or "")
  end
  return p
end

local function json_ok(dados)
  return 200, "application/json; charset=utf-8", Json.codifica(dados)
end

local function json_erro(status, mensagem)
  return status, "application/json; charset=utf-8",
    Json.codifica({erro = mensagem})
end

local function resumo_complexo(nome, por_dim)
  local b = Homologia.betti(por_dim, 3)
  return {
    complexo = nome,
    vertices = Complexo.conta(por_dim, 0),
    arestas = Complexo.conta(por_dim, 1),
    faces = Complexo.conta(por_dim, 2),
    tetraedros = Complexo.conta(por_dim, 3),
    euler = Complexo.euler(por_dim),
    betti = {b[1], b[2], b[3]},
  }
end

-- Página inicial (HTML em pt-BR).
function Web.pagina_inicial()
  local linhas = {
    "<!DOCTYPE html>",
    '<html lang="pt-BR">',
    "<head>",
    '<meta charset="utf-8">',
    "<title>ARA 332 — Topologia Computacional</title>",
    "</head>",
    "<body>",
    "<h1>ARA 332 — Topologia Computacional</h1>",
    "<p><em>A forma por trás dos buracos.</em></p>",
    "<p>Agente de topologia computacional em Lua, por allyxzs. Complexos",
    "simpliciais, característica de Euler, números de Betti sobre GF(2),",
    "subdivisão baricêntrica e complexos de Vietoris–Rips.</p>",
    "<h2>API</h2>",
    "<ul>",
    "<li><code>/api/euler?complexo=toro</code> — característica de Euler</li>",
    "<li><code>/api/betti?complexo=toro</code> — números de Betti</li>",
    "<li><code>/api/rips?pontos=0,0;1,0;0,1&amp;limiar=1.5</code> — Vietoris–Rips</li>",
    "<li><code>/api/complexo.svg</code> — triangulação da esfera em SVG</li>",
    "</ul>",
    "<p>Complexos: esfera, toro, klein, projetivo, mobius, disco.</p>",
    "<p>Exemplos: esfera χ = 2, b = (1, 0, 1); toro χ = 0, b = (1, 2, 1);",
    "garrafa de Klein χ = 0, b = (1, 2, 1).</p>",
    "</body>",
    "</html>",
    "",
  }
  return table.concat(linhas, "\n")
end

-- Despacha uma requisição. Devolve (status, content-type, corpo).
function Web.responder(metodo, caminho, query)
  if metodo ~= "GET" then
    return json_erro(405, "método não permitido, use GET")
  end

  if caminho == "/" then
    return 200, "text/html; charset=utf-8", Web.pagina_inicial()
  end

  if caminho == "/api/euler" or caminho == "/api/betti" then
    local p = parametros(query)
    if not p.complexo or p.complexo == "" then
      return json_erro(400, "parâmetro complexo é obrigatório (esfera, toro, klein, projetivo, mobius, disco)")
    end
    local por_dim = Triangulacoes.por_nome(p.complexo)
    if not por_dim then
      return json_erro(400, "complexo desconhecido: " .. p.complexo)
    end
    return json_ok(resumo_complexo(p.complexo, por_dim))
  end

  if caminho == "/api/rips" then
    local p = parametros(query)
    if not p.pontos or p.pontos == "" then
      return json_erro(400, "parâmetro pontos é obrigatório (ex.: 0,0;1,0;0,1)")
    end
    if not p.limiar or p.limiar == "" then
      return json_erro(400, "parâmetro limiar é obrigatório")
    end
    local limiar = tonumber(p.limiar)
    if not limiar or limiar < 0 then
      return json_erro(400, "limiar deve ser um número >= 0")
    end
    local pontos, erro = Rips.analisa_pontos(p.pontos)
    if not pontos then return json_erro(400, erro) end
    local por_dim = Rips.complexo(pontos, limiar)
    local dados = resumo_complexo("rips", por_dim)
    dados.pontos = #pontos
    dados.limiar = limiar
    return json_ok(dados)
  end

  if caminho == "/api/complexo.svg" then
    return 200, "image/svg+xml; charset=utf-8", Triangulacoes.svg_tetraedro()
  end

  return json_erro(404, "rota desconhecida")
end

-- Monta a resposta HTTP completa (status line + cabeçalhos + corpo).
function Web.resposta_http(status, tipo, corpo)
  local texto = STATUS_TEXTO[status] or "OK"
  return "HTTP/1.1 " .. status .. " " .. texto .. "\r\n"
    .. "Content-Type: " .. tipo .. "\r\n"
    .. "Content-Length: " .. #corpo .. "\r\n"
    .. "Connection: close\r\n"
    .. "\r\n" .. corpo
end

-- Analisa o texto bruto de uma requisição HTTP.
-- Devolve (metodo, caminho, query, bytes_consumidos) ou nil quando
-- a requisição ainda está incompleta (faltam cabeçalhos ou corpo).
local function analisa_requisicao(texto)
  local fim = string.find(texto, "\r\n\r\n", 1, true)
  if not fim then return nil end
  local linha = string.match(texto, "^([^\r\n]*)")
  if not linha then return nil end
  local metodo, alvo = string.match(linha, "^(%S+)%s+(%S+)")
  if not metodo or not alvo then return nil end
  local caminho, query = string.match(alvo, "^([^?]*)%??(.*)$")
  local consumido = fim + 3
  local tamanho = string.match(texto, "[Cc]ontent%-[Ll]ength:%s*(%d+)")
  if tamanho then
    tamanho = tonumber(tamanho)
    if #texto < consumido + tamanho then return nil end
    consumido = consumido + tamanho
  end
  return metodo, caminho, query, consumido
end

local function dorme(segundos)
  os.execute("sleep " .. segundos)
end

local function ler_arquivo(caminho)
  local f = io.open(caminho, "r")
  if not f then return nil end
  local conteudo = f:read("*a")
  f:close()
  return conteudo
end

local function mata(pid)
  if not pid then return end
  os.execute("kill " .. pid .. " 2>/dev/null")
  dorme(0.1)
  if os.execute("kill -0 " .. pid .. " 2>/dev/null") then
    os.execute("kill -9 " .. pid .. " 2>/dev/null")
  end
end

-- Mata processos `nc` que já estejam ouvindo na porta (sobra de um
-- servidor anterior interrompido com Ctrl+C, cujo `nc` filho sobrevive).
-- Localiza os PIDs com `ss`, sem padrões que casem com o próprio shell.
local function limpa_nc_antigo(porta)
  local h = io.popen("ss -ltnp 2>/dev/null")
  if not h then return end
  local out = h:read("*a")
  h:close()
  for linha in string.gmatch(out, "[^\n]+") do
    if string.find(linha, ":" .. porta .. " ", 1, true) then
      local pid = string.match(linha, '%("nc",pid=(%d+)')
      if pid then os.execute("kill " .. pid .. " 2>/dev/null") end
    end
  end
  dorme(0.2)
end

-- Sobe o servidor HTTP em 127.0.0.1:porta. Roda até receber SIGINT.
-- Requer `nc` (netcat) instalado. Usa um único `nc -l -k` (fica
-- ouvindo sempre, sem janela entre conexões): o `nc` escreve todas
-- as requisições num arquivo, que o Lua lê por offset, e lê as
-- respostas de um FIFO que o Lua mantém aberto.
function Web.serve(porta)
  if not os.execute("command -v nc >/dev/null 2>&1") then
    io.stderr:write("erro: o comando serve precisa do `nc` (netcat) instalado.\n")
    io.stderr:write("No Ubuntu: sudo apt install netcat-openbsd\n")
    os.exit(1)
  end
  local base = "/tmp/ara332-serve-" .. porta
  local fifo = base .. ".fifo"
  local reqf = base .. ".req"
  local pidf = base .. ".pid"
  limpa_nc_antigo(porta)
  os.execute("rm -f " .. fifo .. " " .. reqf .. " " .. pidf)
  os.execute("mkfifo " .. fifo)
  -- Abre o FIFO em leitura+escrita: não bloqueia e o mantém aberto pelo
  -- tempo de vida do servidor, para o `nc` poder ler as respostas.
  local f = io.open(fifo, "r+")
  if not f then
    io.stderr:write("erro: não consegui abrir o FIFO do servidor.\n")
    os.exit(1)
  end
  local function inicia_nc()
    os.execute("(nc -l -s 127.0.0.1 -k -p " .. porta .. " < " .. fifo .. " > " .. reqf
      .. " & echo $! > " .. pidf .. ")")
    dorme(0.2)
    local txt = ler_arquivo(pidf)
    return txt and tonumber(txt) or nil
  end
  local pid = inicia_nc()
  print("ARA 332 servindo em http://127.0.0.1:" .. porta)
  print("Pressione Ctrl+C para parar.")
  local offset = 1
  while true do
    local texto = ler_arquivo(reqf) or ""
    local resto = string.sub(texto, offset)
    local metodo, caminho, query, consumido = analisa_requisicao(resto)
    if metodo then
      local status, tipo, corpo = Web.responder(metodo, caminho, query)
      f:write(Web.resposta_http(status, tipo, corpo))
      f:flush()
      offset = offset + consumido
    else
      dorme(0.05)
    end
    -- Evita o arquivo de requisições crescer sem limite: a cada 64 KB
    -- consumidos, reinicia o `nc` e o arquivo (janela breve, sem
    -- requisição pendente neste ponto).
    if offset > 65536 then
      mata(pid)
      os.execute("rm -f " .. reqf .. " " .. pidf)
      pid = inicia_nc()
      offset = 1
    end
  end
end

return Web
