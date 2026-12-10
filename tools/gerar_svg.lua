-- gerar_svg.lua — gera assets/complexo.svg com o próprio projeto.
-- Rode na raiz do projeto: lua tools/gerar_svg.lua
package.path = "src/?.lua;" .. package.path

local Triangulacoes = require "ara332.triangulacoes"

local f = io.open("assets/complexo.svg", "w")
f:write(Triangulacoes.svg_tetraedro())
f:close()
print("assets/complexo.svg gerado")
