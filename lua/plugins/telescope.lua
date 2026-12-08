local search = require("config.search")

local function live_grep(cwd, query)
  local case_sensitive = search.options.case_sensitive
  local whole_word = search.options.whole_word
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  require("telescope.builtin").live_grep({
    cwd = cwd,
    default_text = query,
    prompt_title = string.format(
      "Live Grep [Match Case: %s] [Whole Word: %s]",
      case_sensitive and "On" or "Off",
      whole_word and "On" or "Off"
    ),
    additional_args = function()
      return vim.list_extend({ "--hidden", "--glob=!.git", "--glob=!node_modules" }, search.rg_args())
    end,
    attach_mappings = function(prompt_bufnr, map)
      local function toggle(option)
        local current_query = action_state.get_current_line()
        search.toggle(option)
        actions.close(prompt_bufnr)
        vim.schedule(function()
          live_grep(cwd, current_query)
        end)
      end

      for _, mode in ipairs({ "i", "n" }) do
        map(mode, "<M-c>", function()
          toggle("case_sensitive")
        end, { desc = "Toggle Match Case" })
        map(mode, "<M-w>", function()
          toggle("whole_word")
        end, { desc = "Toggle Whole Word" })
      end
      return true
    end,
  })
end

-- Repeat a picker move by the typed count so `5j` / `5k` work with the relative numbers
local function counted(name)
  return function(prompt_bufnr)
    local move = require("telescope.actions")[name]
    for _ = 1, vim.v.count1 do
      move(prompt_bufnr)
    end
  end
end

return {
  {
    "nvim-telescope/telescope.nvim",
    keys = {
      { "<leader>/", false },
      {
        "<leader>//",
        function()
          live_grep(LazyVim.root() or vim.uv.cwd(), "")
        end,
        desc = "Grep (Root Dir)",
      },
      {
        "<leader>/c",
        function()
          search.toggle("case_sensitive")
        end,
        desc = "Toggle Search Match Case",
      },
      {
        "<leader>/w",
        function()
          search.toggle("whole_word")
        end,
        desc = "Toggle Search Whole Word",
      },
      {
        "<leader>sG",
        function()
          live_grep(vim.uv.cwd(), "")
        end,
        desc = "Grep (cwd)",
      },
      {
        "<leader>b",
        function()
          require("telescope.builtin").buffers({ initial_mode = "normal" })
        end,
        desc = "Switch Open Buffers",
      },
      { "<leader>bf", false },
      -- Cmd+P → find files (like VS Code)
      { "<D-p>", LazyVim.pick("files"), desc = "Find Files (Cmd+P)", mode = { "n", "i", "x" } },
      { "<leader>fc", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Find in Current File" },
      {
        "<leader>fg",
        function()
          live_grep(LazyVim.root() or vim.uv.cwd(), "")
        end,
        desc = "Search Project Text",
      },
      {
        "<leader>sw",
        function()
          require("telescope.builtin").grep_string({ word_match = search.options.whole_word and "-w" or nil })
        end,
        desc = "Word Under Cursor",
      },
      -- VS Code terminal sends this for Cmd+P (see keybindings.json)
      { "<C-M-S-F11>", LazyVim.pick("files"), desc = "Find Files (Cmd+P)", mode = { "n", "i", "x" } },
      { "<D-S-p>", "<cmd>Telescope commands<cr>", desc = "Command Palette", mode = { "n", "i", "x" } },
    },
    init = function()
      -- Relative numbers in picker results so `5j` / `12k` + <CR> work in normal mode
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "TelescopeResults",
        callback = function(args)
          local win = vim.fn.bufwinid(args.buf)
          if win ~= -1 then
            vim.wo[win].number = true
            vim.wo[win].relativenumber = true
          end
        end,
      })
    end,
    opts = {
      defaults = {
        disable_devicons = false, -- file icons in every Telescope picker
        mappings = {
          n = {
            j = counted("move_selection_next"),
            k = counted("move_selection_previous"),
          },
        },
        -- fd respects .gitignore so node_modules is skipped automatically.
        -- These are a fallback for anything not in .gitignore.
        file_ignore_patterns = {
          "vendor/",
          "%.lock",
          "package%-lock%.json",
        },
      },
      pickers = {
        find_files = {
          -- Use fd: fast, respects .gitignore, never enters node_modules
          find_command = { "fd", "--type", "f", "--hidden", "--follow", "--exclude", ".git" },
        },
        live_grep = {
          additional_args = { "--hidden", "--glob=!.git", "--glob=!node_modules" },
        },
        grep_string = {
          additional_args = function()
            return vim.list_extend({ "--hidden", "--glob=!.git", "--glob=!node_modules" }, search.rg_args())
          end,
        },
      },
    },
  },

  -- telescope-fzf-native for significantly faster fuzzy finding
  {
    "nvim-telescope/telescope-fzf-native.nvim",
    build = "make",
    dependencies = { "nvim-telescope/telescope.nvim" },
    config = function()
      require("telescope").load_extension("fzf")
    end,
  },
}
