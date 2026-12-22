return {
  {
    'Julian/lean.nvim',
    event = { 'BufReadPre *.lean', 'BufNewFile *.lean' },

    dependencies = {
      -- optional dependencies:

      -- 'nvim-telescope/telescope.nvim', -- for Lean-specific pickers
      -- 'andymass/vim-matchup',          -- for enhanced % motion behavior
      -- 'andrewradev/switch.vim',        -- for switch support
      -- 'tomtom/tcomment_vim',           -- for commenting
    },

    init = function()
      ---@type lean.Config
      vim.g.lean_config = { -- see the manual for full configuration options
        mappings = true,
      }
    end,
  },
  {
    dir = "~/Workspace/dsh-plugins/dsh-agent-bridge.nvim",
    config = function()
      require("dsh_agent_bridge").setup()
    end,
  },
  {
    "Mathijs-Bakker/godotdev.nvim",
    dependencies = { "nvim-dap", "nvim-dap-ui", "nvim-treesitter" },
    config = function()
      require("godotdev").setup({
        editor_host = "127.0.0.1", -- Godot editor host
        editor_port = 6005, -- Godot LSP port
        debug_port = 6006, -- Godot debugger port
        godot_path = "godot", -- executable used by :GodotRun* and health checks
        csharp = true, -- Enable C# Installation Support
        autostart_editor_server = false, -- opt-in: start a Neovim server automatically on setup
        formatter = "gdscript-formatter", -- "gdscript-formatter" | "gdformat" | false
        formatter_cmd = nil, -- string or argv list; default gdscript-formatter adds "--reorder-code"
        inline_hints = {
          enabled = false, -- enable Neovim inlay hints when the attached server supports them
        },
        run = {
          console = {
            enabled = false, -- capture :GodotRun* output in Neovim; these runs are no longer detached
            renderer = "buffer", -- "buffer" | "float"
            buffer = {
              position = "bottom", -- "right" | "bottom" | "current"
              size = 0.3,
            },
            float = {
              width = 0.8,
              height = 0.25,
              border = "rounded",
            },
          },
        },
        scene_tree = {
          buffer = {
            position = "left", -- "left" | "right"
            size = 0.35,
          },
          icons = "nerdfont", -- "nerdfont" | "ascii" | false | { generic = "...", script_suffix = "...", types = { Node2D = "..." } }
          icon_colors = {
            generic = { fg = "white" },
            groups = {
              White = { fg = "white" },
              Grey = { fg = "grey" },
              Blue = { fg = "blue" },
              Red = { fg = "red" },
              Green = { fg = "green" },
              Purple = { fg = "magenta" },
              Yellow = { fg = "gold" },
            },
          },
        },
        editor_server = {
          address = nil, -- nil uses the current server or the platform default
          remove_stale_socket = true,
        },
        treesitter = {
          auto_setup = true, -- convenience default; disable if you manage nvim-treesitter yourself
          ensure_installed = { "gdscript" },
        },
        docs = {
          renderer = "float", -- default: open docs in a floating window
          fallback_renderer = "browser", -- nil | "browser" | "buffer"; browser is the only fetch-recovery fallback
          missing_symbol_feedback = "message", -- "message" | "notify"
          version = "stable", -- e.g. "stable", "latest", "4.5"
          language = "en",
          source_ref = "master", -- godot-docs git ref used for floating docs
          source_base_url = nil, -- optional override for raw docs source
          timeout_ms = 10000,
          cache = {
            enabled = true,
            max_entries = 64,
          },
          float = {
            width = 0.8,
            height = 0.8,
            border = "rounded",
          },
          buffer = {
            position = "right", -- "right" | "bottom" | "current"
            size = 0.4,
          },
        },
      })
    end,
  },
  -- remote development
  -- {
  --   "chipsenkbeil/distant.nvim",
  --   branch = "v0.3",
  --   config = function()
  --     require("distant"):setup()
  --   end,
  -- },
  -- live html
  -- {
  --   "barrett-ruth/live-server.nvim",
  --   build = "pnpm add -g live-server",
  --   cmd = { "LiveServerStart", "LiveServerStop" },
  --   config = true,
  -- },

  -- { "mg979/vim-visual-multi" },
  -- {
  --   "ggml-org/llama.vim",
  --   init = function()
  --     vim.g.llama_config = {
  --       endpoint_fim = "http://127.0.0.1:8080/infill",
  --       endpoint_inst = "http://127.0.0.1:8080/v1/chat/completions",
  --       -- 4. 交互与界面体验优化
  --       -- ==========================================
  --       show_info = 1, -- 1=极简模式 (推荐)，2=详细模式 (状态栏会疯狂闪动)
  --       auto_fim = true, -- 保持开启，边打字边补全
  --     }
  --   end,
  -- },
  -- {
  --   "iamcco/markdown-preview.nvim",
  --   cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  --   build = "cd app && yarn install",
  --   init = function()
  --     vim.g.mkdp_filetypes = { "markdown" }
  --   end,
  --   ft = { "markdown" },
  -- },
  {
    "saghen/blink.cmp",
    dependencies = {
      {
        "Kaiser-Yang/blink-cmp-dictionary",
        dependencies = { "nvim-lua/plenary.nvim" },
      },
    },
    opts = {
      sources = {
        -- Add 'dictionary' to the list
        default = { "dictionary", "lsp", "path", "buffer" },
        providers = {
          dictionary = {
            module = "blink-cmp-dictionary",
            name = "Dict",
            -- Make sure this is at least 2.
            -- 3 is recommended
            max_items = 6,
            min_keyword_length = 3,
            opts = {
              -- options for blink-cmp-dictionary
              dictionary_files = { vim.fn.expand("~/.config/nvim/dictionary/words.dict") },
              -- dictionary_directories = vim.fn.expand("~/.config/nvim/dictionary"),
            },
          },
        },
      },
    },
  },
  {
    "coder/claudecode.nvim",
    opts = {
      terminal = {
        provider = "external",
        provider_opts = {
          external_terminal_cmd = "kitty -e %s", -- Replace with your preferred terminal program. %s is replaced with claude command
        },
      },
    },
  },
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()

      local set = vim.keymap.set

      -- Add or skip cursor above/below the main cursor.
      set({ "n", "x" }, "<up>", function()
        mc.lineAddCursor(-1)
      end)
      set({ "n", "x" }, "<down>", function()
        mc.lineAddCursor(1)
      end)
      set({ "n", "x" }, "<leader><up>", function()
        mc.lineSkipCursor(-1)
      end)
      set({ "n", "x" }, "<leader><down>", function()
        mc.lineSkipCursor(1)
      end)

      set("x", "M", mc.matchCursors)
      set({ "n", "x" }, "<a-a>", mc.matchAllAddCursors)
      -- Add or skip adding a new cursor by matching word/selection
      set({ "n", "x" }, "<a-n>", function()
        mc.matchAddCursor(1)
      end)
      set({ "n", "x" }, "<a-s>", function()
        mc.matchSkipCursor(1)
      end)
      -- set({ "n", "x" }, "<leader>N", function()
      --   mc.matchAddCursor(-1)
      -- end)
      -- set({ "n", "x" }, "<leader>S", function()
      --   mc.matchSkipCursor(-1)
      -- end)

      -- Add and remove cursors with control + left click.
      set("n", "<c-leftmouse>", mc.handleMouse)
      set("n", "<c-leftdrag>", mc.handleMouseDrag)
      set("n", "<c-leftrelease>", mc.handleMouseRelease)

      -- Disable and enable cursors.
      -- set({ "n", "x" }, "<c-q>", mc.toggleCursor)

      -- Mappings defined in a keymap layer only apply when there are
      -- multiple cursors. This lets you have overlapping mappings.
      mc.addKeymapLayer(function(layerSet)
        -- Select a different cursor as the main one.
        layerSet({ "n", "x" }, "<left>", mc.prevCursor)
        layerSet({ "n", "x" }, "<right>", mc.nextCursor)

        -- Delete the main cursor.
        layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor)

        -- Enable and clear cursors using escape.
        layerSet("n", "<esc>", function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
          else
            mc.clearCursors()
          end
        end)
      end)

      -- Customize how cursors look.
      local hl = vim.api.nvim_set_hl
      hl(0, "MultiCursorCursor", { reverse = true })
      hl(0, "MultiCursorVisual", { link = "Visual" })
      hl(0, "MultiCursorSign", { link = "SignColumn" })
      hl(0, "MultiCursorMatchPreview", { link = "Search" })
      hl(0, "MultiCursorDisabledCursor", { reverse = true })
      hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
      hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
    end,
  },
  -- fast expand(select) text
  {
    "sustech-data/wildfire.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("wildfire").setup({
        surrounds = {
          { "(", ")" },
          { "{", "}" },
          { "<", ">" },
          { "[", "]" },
          { '"', '"' },
          { " ", " " },
          { "'", "'" },
          { ",", "," },
          { ", ", ", " },
        },
        keymaps = {
          init_selection = "<M-=>",
          node_incremental = "<M-=>",
          node_decremental = "<M-->",
        },
        filetype_exclude = { "qf" }, --keymaps will be unset in excluding filetypes
      })
    end,
  },
  -- -- fold code with za or zc
  {
    "kevinhwang91/nvim-ufo",
    dependencies = "kevinhwang91/promise-async",
    config = function()
      vim.o.foldcolumn = "1" -- '0' is not bad
      vim.o.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
      vim.o.foldlevelstart = 99
      vim.o.foldenable = true

      -- Using ufo provider need remap `zR` and `zM`. If Neovim is 0.6.1, remap yourself
      vim.keymap.set("n", "zR", require("ufo").openAllFolds)
      vim.keymap.set("n", "zM", require("ufo").closeAllFolds)
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities.textDocument.foldingRange = {
        dynamicRegistration = false,
        lineFoldingOnly = true,
      }
      local language_servers = vim.lsp.get_clients() -- or list servers manually like {'gopls', 'clangd'}
      for _, ls in ipairs(language_servers) do
        require("lspconfig")[ls].setup({
          capabilities = capabilities,
          -- you can add other fields for setting up lsp server in this table
        })
      end
      require("ufo").setup()
    end,
  },
  -- LazyVim leaves snacks.image opt-in, so markdown and image buffers stay text;
  -- kitty speaks the graphics protocol, so turn the module on
  {
    "folke/snacks.nvim",
    opts = {
      image = { enabled = true },
    },
  },
  -- LazyVim default explorer: install_version 7 keeps the neo-tree extra enabled
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      -- One trash backend for trash and restore instead of the gio/XDG fallbacks
      trash = { command = { "trash-put", "--" } },
      filesystem = {
        window = {
          mappings = {
            -- Trash instead of permanent delete, scoped to the file tree only;
            -- the buffers and git_status sources keep their own `d`
            ["d"] = "trash",
          },
        },
      },
    },
  },
}
