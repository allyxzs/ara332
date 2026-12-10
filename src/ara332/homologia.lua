-- homologia.lua — números de Betti sobre GF(2) por redução da matriz
-- de bordo (algoritmo padrão da homologia computacional).
--
-- ARA 332 — Topologia Computacional, por allyxzs.
-- Para cada k: b_k = n_k - posto(D_k) - posto(D_{k+1}), onde D_k é a
-- matriz de bordo (k-simplexos -> (k-1)-simplexos) sobre GF(2) e n_k é
-- o número de k-simplexos. O posto é o número de pivôs da redução por
-- colunas: cada coluna é o conjunto de linhas (faces) do simplexo;
-- enquanto a linha mais baixa ("low") já tem pivô, soma-se (XOR) a
-- coluna do pivô.

local Complexo = require "ara332.complexo"

local Homologia = {}

-- Posto da matriz de bordo D_k sobre GF(2).
function Homologia.posto_bordo(por_dim, k)
  if k <= 0 then return 0 end
  local simplices = Complexo.lista(por_dim, k)
  if #simplices == 0 then return 0 end
  local indice = {}
  for i, s in ipairs(Complexo.lista(por_dim, k - 1)) do
    indice[Complexo.chave(s)] = i
  end
  local pivots = {}
  local rank = 0
  for _, s in ipairs(simplices) do
    local col = {}
    for i = 1, #s do
      local f = {}
      for j = 1, #s do
        if j ~= i then f[#f + 1] = s[j] end
      end
      col[indice[Complexo.chave(f)]] = true
    end
    while true do
      local low = nil
      for r in pairs(col) do
        if not low or r > low then low = r end
      end
      if not low then break end
      local p = pivots[low]
      if not p then
        pivots[low] = col
        rank = rank + 1
        break
      end
      for r in pairs(p) do
        if col[r] then col[r] = nil else col[r] = true end
      end
    end
  end
  return rank
end

-- Números de Betti b_0..b_kmax (tabela indexada a partir de 1: b[1] = b0).
function Homologia.betti(por_dim, kmax)
  kmax = kmax or 3
  local b = {}
  for k = 0, kmax do
    local n = Complexo.conta(por_dim, k)
    local rk = Homologia.posto_bordo(por_dim, k)
    local rk1 = Homologia.posto_bordo(por_dim, k + 1)
    b[k + 1] = n - rk - rk1
  end
  return b
end

-- Característica de Euler pela soma alternada dos Betti.
-- Deve coincidir com Complexo.euler (teorema de Euler-Poincaré).
function Homologia.euler_via_betti(por_dim, kmax)
  local b = Homologia.betti(por_dim, kmax or 3)
  local x = 0
  for k, bk in ipairs(b) do
    if (k - 1) % 2 == 0 then x = x + bk else x = x - bk end
  end
  return x
end

return Homologia
