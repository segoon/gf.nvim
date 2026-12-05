.PHONY: test format lint
NVIM ?= nvim
test:
	$(NVIM) --headless -u NONE -i NONE -l tests/health.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/registry.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/discovery.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/matcher_api.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/syntax.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/bundled.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/cmake_root.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/makefile.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/activation.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/ya_make.lua
	$(NVIM) --headless -u NONE -i NONE -l tests/lazy.lua yamake
	$(NVIM) --headless -u NONE -i NONE -l tests/lazy.lua handled
	$(NVIM) --headless -u NONE -i NONE -l tests/lazy.lua counted
	$(NVIM) --headless -u NONE -i NONE -l tests/lazy.lua extension
format:
	stylua lua tests
lint:
	stylua --check lua tests
	luacheck lua tests --std luajit --globals vim --max-line-length 140
