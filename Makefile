.PHONY: test format lint readme-index check-readme-index
NVIM ?= nvim
test:
	$(NVIM) --headless --noplugin -i NONE -u tests/minimal_init.lua \
		-c "lua require('plenary.test_harness').test_directory('tests', { minimal_init = 'tests/minimal_init.lua' })"
format:
	stylua lua tests scripts
lint: check-readme-index
	stylua --check lua tests scripts
	luacheck lua tests scripts --std luajit --globals vim --max-line-length 140
readme-index:
	$(NVIM) -u NONE -i NONE -l scripts/readme-index.lua
check-readme-index:
	$(NVIM) -u NONE -i NONE -l scripts/readme-index.lua --check
