return {
  -- toggleterm.nvim — persistent floating/split terminals (like VS Code's integrated terminal)
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    keys = {
      { "<D-h>", "<cmd>ToggleTerm direction=horizontal<cr>", desc = "Toggle Terminal Panel", mode = { "n", "i", "t" } },
      -- <C-`> mirrors VS Code's terminal shortcut
      { "<C-`>",     "<cmd>ToggleTerm direction=float<cr>",      desc = "Toggle Float Terminal",      mode = { "n", "t" } },
      { "<leader>tt", "<cmd>ToggleTerm direction=float<cr>",     desc = "Terminal (float)" },
      { "<leader>th", "<cmd>ToggleTerm direction=horizontal<cr>",desc = "Terminal (horizontal split)" },
      { "<leader>tv", "<cmd>ToggleTerm direction=vertical<cr>",  desc = "Terminal (vertical split)" },
      { "<leader>tf", "<cmd>ToggleTerm direction=tab<cr>",       desc = "Terminal (full tab)" },
      {
        "<leader>tn",
        function()
          local Terminal = require("toggleterm.terminal").Terminal
          local term = Terminal:new({ direction = "float", dir = vim.fn.getcwd() })
          term.display_name = "Shell " .. term.id
          term:toggle()
        end,
        desc = "New Named Terminal",
      },
      { "<leader>tP", "<cmd>TermSelect<cr>", desc = "Pick Terminal Session" },
      { "<leader>tN", "<cmd>ToggleTermSetName<cr>", desc = "Rename Terminal Session" },
      { "<leader>tp", "<cmd>Telescope buffers<cr>",              desc = "Terminal and Buffer Picker" },
      -- Quickly send a line/selection to the terminal
      { "<leader>ts", "<cmd>ToggleTermSendCurrentLine<cr>",      desc = "Send line to terminal",       mode = "n" },
      { "<leader>ts", "<cmd>ToggleTermSendVisualSelection<cr>",  desc = "Send selection to terminal",  mode = "v" },
    },
    opts = {
      size = function(term)
        if term.direction == "horizontal" then
          return 15
        elseif term.direction == "vertical" then
          return math.floor(vim.o.columns * 0.4)
        end
      end,
      open_mapping = [[<C-`>]],
      hide_numbers = true,
      shade_terminals = false,
      start_in_insert = true,
      insert_mappings = true,   -- <C-`> works while inside the terminal too
      terminal_mappings = true,
      persist_size = true,
      persist_mode = true,
      direction = "float",
      close_on_exit = true,
      shell = vim.o.shell,
      auto_scroll = true,
      float_opts = {
        border = "double",
        width = function() return math.floor(vim.o.columns * 0.85) end,
        height = function() return math.floor(vim.o.lines * 0.80) end,
        winblend = 5,
      },
      winbar = {
        enabled = true,
        name_formatter = function(term)
          return string.format("  %02d  %s  | Esc: normal  Ctrl-q: hide ", term.id, term.display_name or term.name)
        end,
      },
      on_open = function(term)
        local map_opts = { buffer = term.bufnr, silent = true }
        vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], vim.tbl_extend("force", map_opts, { desc = "Terminal: normal mode" }))
        vim.keymap.set("t", "<C-q>", function() term:close() end, vim.tbl_extend("force", map_opts, { desc = "Terminal: hide" }))
        vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], vim.tbl_extend("force", map_opts, { desc = "Terminal: left window" }))
        vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], vim.tbl_extend("force", map_opts, { desc = "Terminal: lower window" }))
        vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], vim.tbl_extend("force", map_opts, { desc = "Terminal: upper window" }))
        vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], vim.tbl_extend("force", map_opts, { desc = "Terminal: right window" }))
        vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], vim.tbl_extend("force", map_opts, { desc = "Terminal: window commands" }))
      end,
    },
    config = function(_, opts)
      require("toggleterm").setup(opts)
    end,
  },

  -- superfile (spf) as the file explorer: Space E opens it in a floating window; picking a file opens it in Neovim
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>E",
        function()
          if vim.fn.executable("spf") == 0 then
            return vim.notify("superfile not found: brew install superfile", vim.log.levels.ERROR)
          end
          local chooser = vim.fn.tempname()
          local dir = vim.fn.expand("%:p:h")
          if vim.fn.isdirectory(dir) == 0 then
            dir = vim.fn.getcwd()
          end
          local w, h = math.floor(vim.o.columns * 0.9), math.floor(vim.o.lines * 0.85)
          local buf = vim.api.nvim_create_buf(false, true)
          local win = vim.api.nvim_open_win(buf, true, {
            relative = "editor",
            width = w,
            height = h,
            col = math.floor((vim.o.columns - w) / 2),
            row = math.floor((vim.o.lines - h) / 2),
            style = "minimal",
            border = "rounded",
          })
          vim.wo[win].winblend = 5
          vim.fn.termopen({ "spf", "--chooser-file", chooser, dir }, {
            on_exit = function()
              if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
              end
              local f = io.open(chooser, "r")
              if f then
                local path = f:read("*l")
                f:close()
                os.remove(chooser)
                if path and path ~= "" then
                  -- Never load the file into a sidebar/special window (snacks explorer); use a normal editor window
                  if vim.bo.buftype ~= "" or vim.bo.filetype == "snacks_picker_list" then
                    for _, w2 in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                      local b = vim.api.nvim_win_get_buf(w2)
                      if vim.api.nvim_win_get_config(w2).relative == "" and vim.bo[b].buftype == "" then
                        vim.api.nvim_set_current_win(w2)
                        break
                      end
                    end
                  end
                  vim.cmd.edit(vim.fn.fnameescape(path))
                end
              end
            end,
          })
          vim.cmd.startinsert()
        end,
        desc = "Explorer (superfile)",
      },
    },
  },
}
