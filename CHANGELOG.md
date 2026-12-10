# Changelog — ARA 332

## 1.0.0 — 2026-12-09

- Primeiro lançamento: agente de topologia computacional em Lua 5.4, só a stdlib.
- Complexos simpliciais: fecho, esqueleto, link e estrela de um vértice.
- Característica de Euler χ = V − E + F − T e números de Betti sobre GF(2)
  por redução da matriz de bordo.
- Triangulações canônicas: esfera S², toro T², garrafa de Klein, plano
  projetivo RP², faixa de Möbius e disco D².
- Subdivisão baricêntrica (χ invariante), grafo dual e complexo de
  Vietoris–Rips a partir de uma nuvem de pontos.
- CLI em português (`demo`, `euler`, `betti`, `complexo`, `rips`, `serve`).
- Servidor web na porta 3320 com API JSON (usa `nc` como ouvinte TCP).
- Testes com harness próprio em Lua, todos passando.
