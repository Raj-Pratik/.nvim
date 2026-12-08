-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Enable mouse in all modes (required for Ctrl+Click)
vim.opt.mouse = "a"

-- LazyVim's default root detection climbs to the nearest .git/LSP root, which is the whole monorepo.
-- Use the directory nvim was started in instead, so explorer/pickers/grep stay scoped to it.
vim.g.root_spec = { "cwd" }
vim.opt.clipboard = "unnamedplus"
vim.opt.showcmd = true
vim.opt.showcmdloc = "statusline"

vim.g.lazyvim_picker = "telescope"
-- Disable automatic formatting on save (e.g. Prettier via conform.nvim).
-- Toggle for current session with <leader>uf, or globally with <leader>uF.
vim.g.autoformat = false
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.guicursor = "a:block"
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
-- Go uses real tabs; hide the ">" markers LazyVim's `list` shows for them
vim.opt.listchars:append({ tab = "  " })

-- Keep the buffer clean: no error/warning markers (e.g. "cannot find module") and no inlay type hints by default.
-- Re-enable inlay hints on demand with <leader>uh.
-- Diagnostics are dropped at the source so no plugin (tabs, file tree, scrollbar) can show them.
vim.diagnostic.enable(false)
vim.lsp.handlers["textDocument/publishDiagnostics"] = function() end
vim.lsp.handlers["textDocument/diagnostic"] = function() end
vim.api.nvim_create_autocmd("DiagnosticChanged", {
  callback = function(args)
    if #vim.diagnostic.get(args.buf) > 0 then
      vim.diagnostic.reset(nil, args.buf)
    end
  end,
})

-- Silence the nvim-scrollbar v2 migration notice shown at startup
vim.g.scrollbar_v2_notice = false
