-- Linguagem principal: Lua.
-- main.lua — ponto de entrada do ARA 332 (CLI).
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Uso: lua src/main.lua <comando> [argumentos]
-- Comandos: demo, --version, euler, betti, complexo, rips, serve.
-- Uso inválido sai com código 1 e mensagem em português.

local dir = arg[0]:match("^(.*)/[^/]*$") or "."
package.path = dir .. "/?.lua;" .. package.path

local Complexo = require "ara332.complexo"
local Homologia = require "ara332.homologia"
local Triangulacoes = require "ara332.triangulacoes"
local Rips = require "ara332.rips"
local Demo = require "ara332.demo"
local Web = require "ara332.web"

local VERSAO = "ARA 332 1.0.0"

local function uso()
  io.stderr:write("Uso: bin/ara332 <comando> [argumentos]\n")
  io.stderr:write("\n")
  io.stderr:write("Comandos:\n")
  io.stderr:write("  demo                  mostra a demonstração do ARA 332\n")
  io.stderr:write("  --version             mostra a versão\n")
  io.stderr:write("  euler [complexo]      característica de Euler (esfera, toro, klein, projetivo, mobius, disco)\n")
  io.stderr:write("  betti [complexo]      números de Betti sobre GF(2)\n")
  io.stderr:write("  complexo [nome]       dados do complexo (vértices, arestas, faces, Euler, Betti)\n")
  io.stderr:write("  rips <pontos> <limiar>  complexo de Vietoris–Rips (ex.: \"0,0;1,0;0,1\" 1.5)\n")
  io.stderr:write("  serve [--port 3320]   sobe o servidor web local (precisa do `nc`)\n")
  return 1
end

local function erro(msg)
  io.stderr:write("erro: " .. msg .. "\n")
  return uso()
end

local function mostra_complexo(nome)
  local por_dim = Triangulacoes.por_nome(nome)
  if not por_dim then
    return erro("complexo desconhecido: " .. nome
      .. " (use esfera, toro, klein, projetivo, mobius, disco)")
  end
  local entrada = Triangulacoes.catalogo[nome]
  local b = Homologia.betti(por_dim, 3)
  print(entrada[2] .. " (" .. entrada[3] .. ")")
  print("Vértices: " .. Complexo.conta(por_dim, 0))
  print("Arestas: " .. Complexo.conta(por_dim, 1))
  print("Faces: " .. Complexo.conta(por_dim, 2))
  print("Tetraedros: " .. Complexo.conta(por_dim, 3))
  print("Característica de Euler: " .. Complexo.euler(por_dim))
  print(string.format("Números de Betti: b=(%d, %d, %d)", b[1], b[2], b[3]))
  print("Componentes conexas: " .. Complexo.componentes(por_dim))
  return 0
end

local function main(args)
  if #args == 0 then return uso() end
  local cmd = args[1]

  if cmd == "--version" then
    print(VERSAO)
    return 0
  end
  if cmd == "demo" then
    Demo.mostra()
    return 0
  end
  if cmd == "euler" then
    if args[2] then
      local por_dim = Triangulacoes.por_nome(args[2])
      if not por_dim then
        return erro("complexo desconhecido: " .. args[2])
      end
      print(Triangulacoes.catalogo[args[2]][2] .. ": χ = " .. Complexo.euler(por_dim))
      return 0
    end
    for _, nome in ipairs(Triangulacoes.nomes) do
      local entrada = Triangulacoes.catalogo[nome]
      print(entrada[2] .. ": χ = " .. Complexo.euler(entrada[1]()))
    end
    return 0
  end
  if cmd == "betti" then
    if args[2] then
      local por_dim = Triangulacoes.por_nome(args[2])
      if not por_dim then
        return erro("complexo desconhecido: " .. args[2])
      end
      local b = Homologia.betti(por_dim, 3)
      print(string.format("%s: b=(%d, %d, %d)",
        Triangulacoes.catalogo[args[2]][2], b[1], b[2], b[3]))
      return 0
    end
    for _, nome in ipairs(Triangulacoes.nomes) do
      local entrada = Triangulacoes.catalogo[nome]
      local b = Homologia.betti(entrada[1](), 3)
      print(string.format("%s: b=(%d, %d, %d)", entrada[2], b[1], b[2], b[3]))
    end
    return 0
  end
  if cmd == "complexo" then
    if args[2] then return mostra_complexo(args[2]) end
    for _, nome in ipairs(Triangulacoes.nomes) do
      mostra_complexo(nome)
      print("")
    end
    return 0
  end
  if cmd == "rips" then
    if not args[2] or not args[3] then
      return erro('uso: bin/ara332 rips "0,0;1,0;0,1" 1.5')
    end
    local limiar = tonumber(args[3])
    if not limiar or limiar < 0 then
      return erro("limiar deve ser um número >= 0")
    end
    local pontos, msg = Rips.analisa_pontos(args[2])
    if not pontos then return erro(msg) end
    local por_dim = Rips.complexo(pontos, limiar)
    local b = Homologia.betti(por_dim, 3)
    print("Vietoris–Rips: " .. #pontos .. " pontos, limiar " .. args[3])
    print("Vértices: " .. Complexo.conta(por_dim, 0))
    print("Arestas: " .. Complexo.conta(por_dim, 1))
    print("Faces: " .. Complexo.conta(por_dim, 2))
    print("Tetraedros: " .. Complexo.conta(por_dim, 3))
    print("Característica de Euler: " .. Complexo.euler(por_dim))
    print(string.format("Números de Betti: b=(%d, %d, %d)", b[1], b[2], b[3]))
    return 0
  end
  if cmd == "serve" then
    local porta = 3320
    if #args == 3 and args[2] == "--port" and tonumber(args[3]) then
      porta = tonumber(args[3])
    elseif #args ~= 1 then
      return erro("uso: bin/ara332 serve [--port 3320]")
    end
    Web.serve(porta)
    return 0
  end

  return erro("comando desconhecido: " .. cmd)
end

os.exit(main(arg))
