# Tasks

## 1. Disable swap in the Plenary test environment

- [x] 1.1 Run the command below and confirm E303 at the buffer edit. Set `vim.opt.swapfile = false` in `tests/minimal_init.lua`, then repeat the same command and confirm the discovery spec passes.

  ```sh
  nvim --headless --noplugin -i NONE -u tests/minimal_init.lua \
    -c 'set directory=/dev/null/swap' \
    -c "lua require('plenary.busted').run('tests/discovery_spec.lua')"
  ```

- [x] 1.2 Run `make format`, `make lint`, and `make test` from the repository root and confirm all three succeed.
