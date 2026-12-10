LUA ?= lua
LUAC ?= luac
BIN = bin/ara332

test:
	LUA_BIN="$(LUA)" $(LUA) tests/test_ara332.lua

build:
	$(LUAC) -p src/main.lua src/ara332/*.lua
	@echo "sintaxe OK"

demo:
	./$(BIN) demo

version:
	./$(BIN) --version

assets:
	$(LUA) tools/gerar_svg.lua
	python3 tools/make_gifs.py

.PHONY: test build demo version assets
