return {
  -- bufferline — VS Code-style open-file tabs with visible close controls
  {
    "akinsho/bufferline.nvim",
    opts = function(_, opts)
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        always_show_bufferline = true,
        show_buffer_icons = true,
        color_icons = true,
        show_buffer_close_icons = true,
        show_close_icon = true,
        buffer_close_icon = "×",
        close_icon = "×",
        separator_style = "slant",
        indicator = { style = "icon", icon = "•" },
        modified_icon = "●",
        show_tab_indicators = true,
        tab_size = 20,
        max_name_length = 28,
        name_formatter = function(buf)
          return " " .. buf.name
        end,
        diagnostics = "nvim_lsp",
        diagnostics_indicator = function(_, _, diag)
          local out = {}
          if diag.error and diag.error > 0 then
            table.insert(out, " " .. diag.error)
          end
          if diag.warning and diag.warning > 0 then
            table.insert(out, " " .. diag.warning)
          end
          return table.concat(out, " ")
        end,
        offsets = {
          { filetype = "snacks_layout_box", text = "  Explorer", text_align = "left", separator = true },
        },
        close_command = function(bufnr)
          Snacks.bufdelete(bufnr)
        end,
        right_mouse_command = function(bufnr)
          Snacks.bufdelete(bufnr)
        end,
      })
      -- Dracula-coloured tabs: purple active tab, dark inactive tabs, pink accents
      local bar, tab, sel = "#191a21", "#282a36", "#bd93f9"
      local function hl(fg, bg, extra)
        return vim.tbl_extend("force", { fg = fg, bg = bg }, extra or {})
      end
      opts.highlights = {
        fill = hl(nil, bar),
        background = hl("#8b93b8", tab),
        tab = hl("#8b93b8", tab),
        tab_selected = hl("#f8f8f2", tab, { bold = true }),
        tab_separator = hl(bar, tab),
        tab_separator_selected = hl(bar, tab),
        buffer_visible = hl("#a9b0d6", tab),
        buffer_selected = hl("#f8f8f2", tab, { bold = true, italic = false }),
        numbers = hl("#8b93b8", tab),
        numbers_selected = hl("#f8f8f2", tab, { bold = true }),
        close_button = hl("#6272a4", tab),
        close_button_visible = hl("#6272a4", tab),
        close_button_selected = hl("#ff5555", tab),
        modified = hl("#ffb86c", tab),
        modified_visible = hl("#ffb86c", tab),
        modified_selected = hl("#ff79c6", tab),
        duplicate = hl("#6272a4", tab),
        duplicate_visible = hl("#6272a4", tab),
        duplicate_selected = hl("#6272a4", tab),
        separator = hl(bar, tab),
        separator_visible = hl(bar, tab),
        separator_selected = hl(bar, tab),
        indicator_visible = hl(tab, tab),
        indicator_selected = hl(sel, tab),
        error = hl("#ff5555", tab),
        error_selected = hl("#ff5555", tab, { bold = true }),
        warning = hl("#ffb86c", tab),
        warning_selected = hl("#ffb86c", tab, { bold = true }),
        error_diagnostic = hl("#ff5555", tab),
        error_diagnostic_selected = hl("#ff5555", tab),
        warning_diagnostic = hl("#ffb86c", tab),
        warning_diagnostic_selected = hl("#ffb86c", tab),
        offset_separator = hl(bar, bar),
      }
      return opts
    end,
    keys = {
      { "<leader>bp", "<cmd>BufferLinePick<cr>", desc = "Pick Buffer" },
      { "<leader>bc", "<cmd>BufferLineCloseOthers<cr>", desc = "Close Other Buffers" },
      { "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", desc = "Close Buffers to the Left" },
      { "<leader>br", "<cmd>BufferLineCloseRight<cr>", desc = "Close Buffers to the Right" },
      { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous Buffer" },
      { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
    },
  },

  -- lualine — minimal statusline: mode, branch, file, macro recording, position
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        globalstatus = true,
        component_separators = "",
        section_separators = { left = "", right = "" },
        theme = "auto",
        refresh = { statusline = 1000 }, -- keep the clock ticking
      })
      opts.sections = {
        lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
        lualine_b = { { "branch", icon = "" }, { "diff", symbols = { added = " ", modified = " ", removed = " " } } },
        lualine_c = {
          LazyVim.lualine.pretty_path(),
          { "diagnostics", symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " } },
        },
        lualine_x = {
          {
            function()
              return "REC @" .. vim.fn.reg_recording()
            end,
            cond = function()
              return vim.fn.reg_recording() ~= ""
            end,
            color = { fg = "#ff5555", gui = "bold" },
          },
          {
            function()
              local names = {}
              for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
                table.insert(names, c.name)
              end
              return #names > 0 and ("  " .. table.concat(names, ",")) or ""
            end,
          },
          "filetype",
        },
        lualine_y = {
          function()
            return require("config.search").statusline()
          end,
          function()
            return os.date("%a %d %b  %H:%M")
          end,
        },
        lualine_z = { { "progress" }, { "location", separator = { right = "" }, left_padding = 2 } },
      }
      return opts
    end,
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- Themes: Dracula (dark, matches VS Code) and GitHub Light (plain light).
  -- Switch with <leader>uD (dark) / <leader>uL (light).
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "Mofiqul/dracula.nvim",
    name = "dracula",
    lazy = false,
    priority = 1000,
    opts = {
      italic_comment = false,
      show_end_of_buffer = false,
      transparent_bg = vim.g.transparent_bg ~= false, -- toggle with <leader>uB
      -- Yellow folders, and the comment / Python docstring colours from your VS Code settings
      overrides = function(c)
        return {
          Directory = { fg = c.yellow },
          Comment = { fg = "#00fffb" },
          ["@comment"] = { fg = "#00fffb" },
          ["@comment.documentation"] = { fg = "#00fffb" },
          ["@string.documentation"] = { fg = "#93ffd8" },
        }
      end,
    },
  },
  { "projekt0n/github-nvim-theme", name = "github-theme", lazy = true },
  -- Drop the themes LazyVim ships by default
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },

  -- Snacks dashboard header
  {
    "folke/snacks.nvim",
    init = function()
      local function open_dashboard_if_empty(buffer)
        if vim.bo[buffer].buftype ~= "" or vim.api.nvim_buf_get_name(buffer) ~= "" then
          return
        end

        local lines = vim.api.nvim_buf_get_lines(buffer, 0, -1, false)
        if #lines ~= 1 or lines[1] ~= "" then
          return
        end

        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(buffer) or vim.api.nvim_get_current_buf() ~= buffer then
            return
          end
          local current_lines = vim.api.nvim_buf_get_lines(buffer, 0, -1, false)
          if vim.bo[buffer].buftype == "" and vim.api.nvim_buf_get_name(buffer) == ""
            and #current_lines == 1 and current_lines[1] == "" then
            -- Reuse the empty buffer and window instead of a floating dashboard, so `:terminal`
            -- doesn't leave a [No Name] buffer behind and the explorer sidebar doesn't sit under it.
            require("snacks").dashboard.open({ buf = buffer, win = vim.api.nvim_get_current_win() })
          end
        end)
      end

      local group = vim.api.nvim_create_augroup("DashboardOnEmptyBuffer", { clear = true })
      vim.api.nvim_create_autocmd("BufEnter", {
        group = group,
        callback = function(event)
          open_dashboard_if_empty(event.buf)
        end,
      })
      vim.api.nvim_create_autocmd("VimEnter", {
        group = group,
        callback = function()
          -- `nvim <dir>`: cd into it and show the dashboard instead of a directory buffer/explorer
          local name = vim.api.nvim_buf_get_name(0)
          if name ~= "" and vim.fn.isdirectory(name) == 1 then
            vim.cmd.cd(vim.fn.fnameescape(name))
            local old = vim.api.nvim_get_current_buf()
            vim.cmd.enew()
            vim.api.nvim_buf_delete(old, { force = true })
          end
          open_dashboard_if_empty(vim.api.nvim_get_current_buf())
        end,
      })
    end,
    opts = {
      explorer = { replace_netrw = false }, -- never auto-open an explorer when starting on a directory (e.g. `E` in superfile)
      indent = { enabled = false }, -- replaced by the rainbow indent guides (indent-blankline) below
      picker = {
        icons = { files = { enabled = true } }, -- file/folder icons in every snacks picker and the explorer
        actions = {
          -- Label every visible row with Flash; the chosen row is selected and opened
          flash_open = function(picker)
            require("flash").jump({
              pattern = "^",
              label = { after = { 0, 0 } },
              search = {
                mode = "search",
                exclude = {
                  function(win)
                    return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "snacks_picker_list"
                  end,
                },
              },
              action = function(match)
                local idx = picker.list:row2idx(match.pos[1])
                picker.list:_move(idx, true, true)
                picker:action("confirm")
              end,
            })
          end,
        },
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            exclude = { "**/.git" },
            win = {
              list = {
                keys = { ["<leader>j"] = "flash_open" },
                -- Relative numbers so `5j` / `12k` work in the tree
                wo = { number = true, relativenumber = true },
              },
            },
          },
        },
      },
      dashboard = {
        enabled = true,
        preset = {
          header = [[
 ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
 ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
 ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
 ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
 ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
 ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
        },
        -- Header, quick actions, recent files (this cwd), recent projects, startup time
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { icon = " ", title = "Recent Files", section = "recent_files", cwd = true, indent = 2, padding = 1 },
          { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
          { section = "startup" },
        },
      },
    },
  },

  -- VS Code-like scrollbar with git, diagnostic, and search marks
  {
    "petertriho/nvim-scrollbar",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      scrollbar = { thumb = { blend = 25 } },
      exclude = {
        filetypes = {
          snacks_dashboard = true,
          toggleterm = true,
          lazy = true,
          mason = true,
          noice = true,
          aerial = true,
        },
      },
      providers = { gitsigns = true, search = false, diagnostic = false },
    },
  },

  -- Tell LazyVim which colorscheme to use
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "dracula" },
    keys = {
      {
        "<leader>uB",
        function()
          vim.g.transparent_bg = vim.g.transparent_bg == false
          require("dracula").setup({
            italic_comment = false,
            show_end_of_buffer = false,
            transparent_bg = vim.g.transparent_bg,
            overrides = require("lazy.core.config").plugins["dracula"].opts.overrides,
          })
          vim.cmd.colorscheme("dracula")
          vim.notify("Transparent background: " .. (vim.g.transparent_bg and "on" or "off"))
        end,
        desc = "Toggle Transparent Background",
      },
      {
        "<leader>uD",
        function()
          vim.o.background = "dark"
          vim.cmd.colorscheme("dracula")
        end,
        desc = "Dark Theme (Dracula)",
      },
      {
        "<leader>uL",
        function()
          vim.o.background = "light"
          vim.cmd.colorscheme("github_light_default")
        end,
        desc = "Light Theme (GitHub Light)",
      },
    },
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- noice.nvim — VS Code–style command line, messages & notifications popup
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
          ["cmp.entry.get_documentation"] = true,
        },
        hover = { enabled = true },
        signature = { enabled = true },
      },
      presets = {
        bottom_search = true,          -- use a classic bottom cmdline for search
        command_palette = true,        -- position the cmdline and popupmenu together
        long_message_to_split = true,  -- long messages go to a split
        inc_rename = true,             -- enables the inc-rename UI
        lsp_doc_border = true,         -- add a border to hover docs and signature help
      },
      routes = {
        -- suppress common noisy messages
        { filter = { event = "msg_show", find = "%d+L, %d+B" }, opts = { skip = true } },
        { filter = { event = "msg_show", find = "; after #%d+" }, opts = { skip = true } },
        { filter = { event = "msg_show", find = "; before #%d+" }, opts = { skip = true } },
        { filter = { event = "msg_show", kind = "search_count" }, opts = { skip = true } },
      },
    },
    keys = {
      { "<leader>nl", function() require("noice").cmd("last") end,    desc = "Noice: Last Message" },
      { "<leader>nh", function() require("noice").cmd("history") end, desc = "Noice: Message History" },
      { "<leader>nd", function() require("noice").cmd("dismiss") end, desc = "Noice: Dismiss All" },
    },
  },

  -- nvim-notify — better notification popups (noice uses this automatically)
  {
    "rcarriga/nvim-notify",
    opts = {
      timeout = 3000,
      max_height = function() return math.floor(vim.o.lines * 0.75) end,
      max_width = function() return math.floor(vim.o.columns * 0.75) end,
      render = "wrapped-compact",
      stages = "fade",
      top_down = false,
    },
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- aerial.nvim — VS Code Outline panel: symbols sidebar (functions, classes)
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "stevearc/aerial.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    cmd = { "AerialToggle", "AerialOpen", "AerialNavToggle" },
    keys = {
      { "<leader>cs", "<cmd>AerialToggle<cr>",    desc = "Symbol Outline (Aerial)" },
      { "<leader>cS", "<cmd>AerialNavToggle<cr>", desc = "Symbol Nav Float (Aerial)" },
      { "{",          "<cmd>AerialPrev<cr>",       desc = "Prev Symbol" },
      { "}",          "<cmd>AerialNext<cr>",       desc = "Next Symbol" },
    },
    opts = {
      backends = { "lsp", "treesitter", "markdown", "man" },
      layout = {
        max_width = { 40, 0.2 },
        min_width = 20,
        default_direction = "prefer_right",
        placement = "edge",
      },
      attach_mode = "global",
      show_guides = true,
      filter_kind = {
        "Class", "Constructor", "Enum", "Function",
        "Interface", "Module", "Method", "Struct", "Type",
      },
    },
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- barbecue.nvim — VS Code–style breadcrumb bar at the top of each window
  -- Shows: filename > module > Class > method
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "utilyre/barbecue.nvim",
    name = "barbecue",
    version = "*",
    dependencies = {
      "SmiteshP/nvim-navic",
      "nvim-tree/nvim-web-devicons",
    },
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      attach_navic = false,  -- LazyVim already attaches navic via lspconfig
      create_autocmd = true,
      include_buftypes = { "" },
      exclude_filetypes = { "netrw", "toggleterm", "aerial", "oil", "lazy", "mason" },
      modifiers = {
        dirname = ":~:.",
        basename = "",
      },
      show_dirname = true,
      show_basename = true,
      show_modified = true,
      modified_sign = "●",
      show_navic = true,
      context_follow_icon_color = false,
      -- theme auto-detected from colorscheme
    },
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- real-icons.nvim — full-colour image file icons (Ghostty/Kitty; font icons elsewhere)
  -- Needs ImageMagick (`magick`) for the SVG Material pack; `:RealIcons` shows status.
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "Mirsmog/real-icons.nvim",
    cond = not vim.g.vscode,
    lazy = false,
    build = ":RealIcons install",
    opts = {
      integrations = {
        telescope = true,
        snacks_picker = true,
        bufferline = true,
        lualine = true,
      },
    },
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- mini.animate — smooth cursor movement, scrolling & window animations
  -- Cursor glides to its destination instead of teleporting
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "nvim-mini/mini.animate",
    version = false,
    event = "VeryLazy",
    opts = function()
      local animate = require("mini.animate")
      -- Exponential ease-out: snappy start, smoothly decelerates into position
      local timing = animate.gen_timing.exponential({ easing = "out", duration = 150, unit = "total" })
      return {
        cursor = {
          enable = true,
          timing = timing,
          -- "walls" path: cursor travels along row first then column (L-shaped),
          -- giving a distinct directional feel instead of a straight diagonal line
          path = animate.gen_path.walls(),
        },
        scroll = { enable = false }, -- disabled: causes scroll jitter
        resize = { enable = false },
        open   = { enable = false },
        close  = { enable = false },
      }
    end,
  },

  -- ─────────────────────────────────────────────────────────────────────────
  -- indent-rainbow — alternating tinted indent levels, like the VS Code extension
  -- ─────────────────────────────────────────────────────────────────────────
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = function()
      local groups = { "IndentRainbow1", "IndentRainbow2", "IndentRainbow3", "IndentRainbow4" }
      -- Same tints as indent-rainbow's defaults (yellow, green, pink, cyan)
      local tints = { { 255, 255, 64 }, { 127, 255, 127 }, { 255, 127, 255 }, { 79, 236, 236 } }
      require("ibl.hooks").register(require("ibl.hooks").type.HIGHLIGHT_SETUP, function()
        local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
        local bg = normal.bg or (vim.o.background == "light" and 0xffffff or 0x282a36)
        local alpha = vim.o.background == "light" and 0.14 or 0.09
        local function mix(base, tint)
          return math.floor(base * (1 - alpha) + tint * alpha + 0.5)
        end
        local r, g, b = math.floor(bg / 65536) % 256, math.floor(bg / 256) % 256, bg % 256
        for i, group in ipairs(groups) do
          local t = tints[i]
          vim.api.nvim_set_hl(0, group, { bg = string.format("#%02x%02x%02x", mix(r, t[1]), mix(g, t[2]), mix(b, t[3])) })
        end
      end)
      return {
        indent = { char = "", highlight = groups },
        whitespace = { highlight = groups, remove_blankline_trail = false },
        scope = { enabled = false },
      }
    end,
  },

  -- File icons: nvim-web-devicons with each language's own colour (closest a terminal gets to the
  -- VS Code icon theme, which uses images). mini.icons is disabled so every plugin uses devicons.
  { "nvim-mini/mini.icons", enabled = false },
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
    opts = { color_icons = true, default = true },
    config = function(_, opts)
      local devicons = require("nvim-web-devicons")
      devicons.setup(opts)

      -- Give test files (foo.test.ts, foo_test.go, test_foo.py, ...) their own green flask icon
      local function set_test_hl()
        local fg = vim.o.background == "light" and "#1a7f37" or "#50fa7b"
        vim.api.nvim_set_hl(0, "DevIconTestFile", { fg = fg })
      end
      set_test_hl()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_test_hl })

      local function is_test(name)
        name = name:lower()
        return name:find("%.test%.[%w]+$") ~= nil
          or name:find("%.spec%.[%w]+$") ~= nil
          or name:find("_test%.[%w]+$") ~= nil
          or name:find("_spec%.[%w]+$") ~= nil
          or name:find("^test_.+%.py$") ~= nil
          or name:find("^conftest%.py$") ~= nil
          or name:find("tests?%.cs$") ~= nil
      end

      -- Brighten every icon colour by blending it toward white so icons pop on dark/transparent backgrounds
      local function lighten(hex, amount)
        local r, g, b = hex:match("#(%x%x)(%x%x)(%x%x)")
        if not r then
          return hex
        end
        local function mix(v)
          return math.floor(tonumber(v, 16) + (255 - tonumber(v, 16)) * amount)
        end
        return string.format("#%02x%02x%02x", mix(r), mix(g), mix(b))
      end
      local function brighten_icons()
        if vim.o.background == "light" then
          return
        end
        for _, icon in pairs(devicons.get_icons()) do
          if icon.color then
            icon.color = lighten(icon.color, 0.35)
          end
        end
        if devicons.refresh then
          devicons.refresh()
        end
      end
      brighten_icons()

      local get_icon = devicons.get_icon
      devicons.get_icon = function(name, ext, o)
        if type(name) == "string" and is_test(name) then
          return "󰙨", "DevIconTestFile"
        end
        return get_icon(name, ext, o)
      end
    end,
  },
}
