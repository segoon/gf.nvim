.PHONY: test format lint
NVIM ?= nvim
test:
	$(NVIM) --headless --noplugin -i NONE -u tests/minimal_init.lua \
		-c "lua require('plenary.test_harness').test_directory('tests', { minimal_init = 'tests/minimal_init.lua' })"
format:
	stylua lua tests
lint:
	stylua --check lua tests
	luacheck lua tests --std luajit --globals vim --max-line-length 140
