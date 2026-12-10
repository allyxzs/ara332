# ARA 332 — Topologia Computacional

<p align="center">
  <img src="assets/logo.svg" alt="ARA 332 — Topologia Computacional" width="480">
</p>

<p align="center">
  <strong>“A forma por trás dos buracos.”</strong>
</p>

<p align="center">
  Agente de topologia computacional em <strong>Lua 5.4</strong>, só a stdlib, zero dependências externas.
</p>

<p align="center">
  por <strong>allyxzs</strong>
</p>

---

## O que é

O ARA 332 é um agente especializado em **topologia computacional**: ele
trabalha com complexos simpliciais, calcula a característica de Euler e os
números de Betti, subdivide complexos e constrói complexos de
Vietoris–Rips a partir de nuvens de pontos. Tudo com valores exatos e
verificáveis à mão — nada aqui é "mágica de biblioteca": cada estrutura é
construída do zero, da matriz de bordo sobre GF(2) ao union-find.

## Demonstração

![Demo do ARA 332](assets/demo.gif)

![Print do ARA 332](assets/print.png)

```text
ARA 332 — Topologia Computacional
A forma por trás dos buracos.

== Característica de Euler ==
esfera S²: V=4, E=6, F=4, χ=2
toro T²: V=9, E=27, F=18, χ=0
garrafa de Klein: V=9, E=27, F=18, χ=0
plano projetivo RP²: V=6, E=15, F=10, χ=1
faixa de Möbius: V=6, E=12, F=6, χ=0
disco D²: V=3, E=3, F=1, χ=1

== Números de Betti (sobre GF(2)) ==
esfera S²: b=(1, 0, 1)
toro T²: b=(1, 2, 1)
garrafa de Klein: b=(1, 2, 1)
plano projetivo RP²: b=(1, 1, 1)
faixa de Möbius: b=(1, 1, 0)
disco D²: b=(1, 0, 0)

== Homologia e Euler ==
χ = b0 − b1 + b2 em cada superfície:
  esfera S²: 2 = 1 − 0 + 1
  toro T²: 0 = 1 − 2 + 1
  garrafa de Klein: 0 = 1 − 2 + 1
  plano projetivo RP²: 1 = 1 − 1 + 1
  faixa de Möbius: 0 = 1 − 1 + 0
  disco D²: 1 = 1 − 0 + 0

== Subdivisão baricêntrica ==
A subdivisão preserva a característica de Euler:
  esfera S²: χ=2 → χ=2 (V=14, E=36, F=24)
  toro T²: χ=0 → χ=0 (V=54, E=162, F=108)

== Vietoris–Rips ==
3 pontos (0,0),(1,0),(0,1), limiar 1.5: V=3, E=3, F=1, χ=1, b=(1, 0, 0)
4 pontos do quadrado, limiar 1.1: V=4, E=4, χ=0, b=(1, 1, 0)
4 pontos do quadrado, limiar 1.5: V=4, E=6, F=4, T=1, χ=1, b=(1, 0, 0)

== Grafo dual ==
toro: 18 triângulos, cada um com 3 vizinhos no grafo dual
link do vértice 1 no tetraedro: V=3, E=3 (um triângulo)
```

## Instalação

Pré-requisitos: **Lua 5.4** e **Python 3 com Pillow** (só para gerar os
assets com `tools/make_gifs.py`).

Baixe o tarball oficial `lua-5.4.7.tar.gz`, compile e instale na sua
pasta pessoal:

```sh
curl -sL -o lua-5.4.7.tar.gz https://www.lua.org/ftp/lua-5.4.7.tar.gz
tar --no-same-owner -xzf lua-5.4.7.tar.gz
cd lua-5.4.7
make linux
make install INSTALL_TOP="$HOME/lua-5.4"
export PATH="$HOME/lua-5.4/bin:$PATH"
lua -v   # Lua 5.4.7
```

(Se o `make linux` falhar por falta de readline, use `make posix`.)

```sh
git clone https://github.com/allyxzs/ara332.git
cd ara332
./bin/ara332 --version   # ARA 332 1.0.0
```

O lançador `bin/ara332` encontra o Lua no PATH ou em
`$HOME/lua-5.4/bin/lua`.

## Uso (CLI)

```sh
ara332 demo                    # demonstração com os exemplos canônicos
ara332 --version               # ARA 332 1.0.0
ara332 euler                   # χ de todas as superfícies
ara332 euler toro              # χ do toro
ara332 betti                   # Betti de todas as superfícies
ara332 betti klein             # Betti da garrafa de Klein
ara332 complexo                # dados de todos os complexos
ara332 complexo projetivo      # dados do plano projetivo
ara332 rips "0,0;1,0;0,1" 1.5 # Vietoris–Rips de 3 pontos
ara332 serve                   # servidor web na porta 3320
ara332 serve --port 3320
```

Uso inválido sai com código 1 e mensagem em português. O comando `serve`
precisa do `nc` (netcat) instalado — no Ubuntu ele já vem por padrão
(pacote `netcat-openbsd`).

## Matemática, passo a passo

### Complexos simpliciais

Um **complexo simplicial** é um conjunto de vértices, arestas,
triângulos, tetraedros etc. fechado por faces: se um triângulo está no
complexo, as suas três arestas e os seus três vértices também estão. O
ARA 332 constrói o complexo a partir dos simplexos maximais e calcula o
fecho automaticamente.

- **Estrela** de um vértice: todos os simplexos que contêm o vértice.
- **Link** de um vértice: as faces dos simplexos da estrela que não
  contêm o vértice. No tetraedro, o link de um vértice é um triângulo
  (3 vértices, 3 arestas).

### Característica de Euler

Para um complexo com V vértices, E arestas, F triângulos e T tetraedros:

```
χ = V − E + F − T + ...
```

Exemplos: a esfera (tetraedro) tem χ = 4 − 6 + 4 = 2; o toro tem
χ = 9 − 27 + 18 = 0. A característica de Euler é um invariante
topológico: ela não muda quando o complexo é subdividido.

### Números de Betti (homologia sobre GF(2))

Os números de Betti contam os "buracos" de cada dimensão: b₀ é o número
de componentes conexas, b₁ conta os ciclos independentes (túneis e
alças) e b₂ conta as cavidades fechadas.

O cálculo usa o algoritmo padrão da homologia computacional: monta-se a
matriz de bordo D_k (que leva k-simplexos às suas faces) sobre o corpo
GF(2) e reduz-se a matriz por colunas; os pivôs da redução contam o
posto. Então:

```
b_k = n_k − posto(D_k) − posto(D_{k+1})
```

onde n_k é o número de k-simplexos. O b₀ é confirmado de forma
independente por union-find sobre as arestas.

![Triangulação da esfera](assets/complexo.svg)

### As superfícies canônicas

| Superfície | V | E | F | χ | b (GF(2)) |
| --- | --- | --- | --- | --- | --- |
| esfera S² | 4 | 6 | 4 | 2 | (1, 0, 1) |
| toro T² | 9 | 27 | 18 | 0 | (1, 2, 1) |
| garrafa de Klein | 9 | 27 | 18 | 0 | (1, 2, 1) |
| plano projetivo RP² | 6 | 15 | 10 | 1 | (1, 1, 1) |
| faixa de Möbius | 6 | 12 | 6 | 0 | (1, 1, 0) |
| disco D² | 3 | 3 | 1 | 1 | (1, 0, 0) |

A garrafa de Klein merece atenção: sobre GF(2) ela tem b = (1, 2, 1),
não (1, 1, 0). Pela dualidade de Poincaré com coeficientes num corpo,
b₂ = b₀ = 1 numa superfície fechada, e χ = 0 força b₁ = 2. A faixa de
Möbius, que se retrai a um círculo, é quem tem b = (1, 1, 0).

O teorema de Euler–Poincaré fecha a conta em todos os casos:
χ = b₀ − b₁ + b₂.

### Subdivisão baricêntrica

A subdivisão cria um vértice novo no baricentro de cada simplexo e
divide cada simplexo em simplexos menores (um simplexo novo é uma
cadeia de simplexos antigos ordenada por inclusão). A topologia não
muda — e a característica de Euler comprova: a esfera subdividida tem
V=14, E=36, F=24 e χ = 2, igual à original.

### Vietoris–Rips

Dada uma nuvem de pontos e um limiar de distância, o complexo de
Vietoris–Rips inclui um simplexo quando todas as distâncias entre os
seus pontos são menores ou iguais ao limiar. Com o limiar pequeno, só
vértices isolados; ao crescer o limiar, nascem arestas, triângulos e
tetraedros — e os buracos aparecem e desaparecem. É a ideia central da
análise topológica de dados.

Exemplo: 4 pontos nos cantos de um quadrado com limiar 1.1 formam um
ciclo (χ = 0, b = (1, 1, 0)); com limiar 1.5 as diagonais entram, o
quadrado se preenche com 4 triângulos e 1 tetraedro (χ = 1,
b = (1, 0, 0)).

### Grafo dual

O grafo dual de uma triangulação tem um nó por triângulo e uma aresta
entre triângulos que compartilham uma aresta. No toro, cada triângulo
tem exatamente 3 vizinhos no dual.

## Servidor web

```sh
ara332 serve --port 3320
```

Abra <http://127.0.0.1:3320> no navegador.

| Rota | Descrição |
| --- | --- |
| `/` | Página inicial com a demonstração e links da API |
| `/api/euler?complexo=toro` | Característica de Euler em JSON |
| `/api/betti?complexo=toro` | Números de Betti em JSON |
| `/api/rips?pontos=0,0;1,0;0,1&limiar=1.5` | Vietoris–Rips em JSON |
| `/api/complexo.svg` | Triangulação da esfera em SVG |

Contrato da API: **400** quando falta parâmetro ou o parâmetro é
inválido, **404** para rota desconhecida e **405** para método diferente
de GET. As respostas JSON são montadas à mão, sem biblioteca externa.

Exemplo:

```sh
$ curl -s "http://127.0.0.1:3320/api/betti?complexo=toro"
{"arestas":27,"betti":[1,2,1],"complexo":"toro","euler":0,"faces":18,"tetraedros":0,"vertices":9}
```

Detalhe de implementação: Lua não tem sockets na stdlib, então o
`serve` usa o `nc` (netcat) como ouvinte TCP — um único `nc -l -k`
fica ouvindo sempre, escreve todas as requisições num arquivo (que o
Lua lê por offset) e lê as respostas de um FIFO que o Lua mantém
aberto. O despachante (`responder`) é Lua puro e testável sem socket.

## Testes

```sh
make test   # lua tests/test_ara332.lua — harness próprio
make build  # luac -p em todos os fontes (checa a sintaxe)
make demo   # roda a demonstração
```

Os testes cobrem Euler e Betti de cada triangulação canônica, b₀ por
union-find, Euler via Betti, variedades fechadas, link e estrela,
subdivisão baricêntrica (χ invariante), grafo dual, Vietoris–Rips, o
codificador JSON, o despachante web (200/400/404/405), a CLI e a
igualdade byte a byte entre o bloco de demo do README e a saída real.

## Estrutura do projeto

```
ara332/
├── src/
│   ├── main.lua              # ponto de entrada (CLI)
│   └── ara332/
│       ├── complexo.lua      # complexos, fecho, Euler, link, estrela, dual, subdivisão
│       ├── homologia.lua     # Betti sobre GF(2) por redução da matriz de bordo
│       ├── triangulacoes.lua # superfícies canônicas + SVG do tetraedro
│       ├── rips.lua          # complexo de Vietoris–Rips
│       ├── json.lua          # codificador JSON mínimo
│       ├── web.lua           # API HTTP + servidor com `nc`
│       └── demo.lua          # demonstração determinística
├── tests/test_ara332.lua     # harness próprio de testes
├── bin/ara332                # lançador executável
├── tools/
│   ├── make_gifs.py          # gera demo.gif e print.png
│   └── gerar_svg.lua         # gera assets/complexo.svg
├── assets/                   # logo.svg, complexo.svg, demo.gif, print.png
├── Makefile
└── .github/workflows/ci.yml  # CI: testes + demo + --version + fumaça do servidor
```

## Licença

MIT — veja [LICENSE](LICENSE).
