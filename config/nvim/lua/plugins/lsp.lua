return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "stevearc/conform.nvim",
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      "nvim-telescope/telescope.nvim",
      "b0o/schemastore.nvim",
      "nvimdev/lspsaga.nvim",
    },
    config = function()
      vim.diagnostic.config({
        virtual_text = false,
        update_in_insert = false,
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()

      local yamlSchemas = require("schemastore").yaml.schemas()
      local jsonSchemas = require("schemastore").json.schemas()

      local servers = {
        cssls = {},
        html = {},
        jsonls = {
          settings = {
            json = {
              schemas = jsonSchemas,
              validate = { enable = true },
              format = { enable = true },
            },
            jsonc = {
              schemas = jsonSchemas,
              validate = { enable = true },
              format = { enable = true },
            },
          },
        },
        lua_ls = {
          settings = {
            Lua = {
              runtime = { version = "LuaJIT" },
              diagnostics = {
                globals = { "vim" },
              },
              workspace = {
                library = vim.api.nvim_get_runtime_file("", true),
                checkThirdParty = false,
              },
              telemetry = { enable = false },
            },
          },
        },
        rust_analyzer = {},
        tombi = {},
        ts_ls = {
          settings = {
            typescript = {
              tsserver = {
                useSyntaxServer = false,
              },
              inlayHints = {
                includeInlayParameterNameHints = "literal",
                includeInlayParameterNameHintsWhenArgumentMatchesName = false,
                includeInlayFunctionParameterTypeHints = true,
                includeInlayVariableTypeHints = false,
                includeInlayPropertyDeclarationTypeHints = true,
                includeInlayFunctionLikeReturnTypeHints = true,
                includeInlayEnumMemberValueHints = true,
              },
            },
            javascript = {
              inlayHints = {
                includeInlayParameterNameHints = "all",
                includeInlayParameterNameHintsWhenArgumentMatchesName = false,
                includeInlayFunctionParameterTypeHints = true,
                includeInlayVariableTypeHints = true,
                includeInlayPropertyDeclarationTypeHints = true,
                includeInlayFunctionLikeReturnTypeHints = true,
                includeInlayEnumMemberValueHints = true,
              },
            },
          },
        },
        yamlls = {
          settings = {
            yaml = {
              schemaStore = { enable = false, url = "" },
              schemas = yamlSchemas,
              validate = true,
              format = { enable = true },
            },
          },
        },
      }

      local stylers = {
        eslint_d = {},
        prettier = {},
        prettierd = {},
        stylua = {},
      }

      require("conform").setup({
        formatters_by_ft = {
          lua = { "stylua" },
          javascript = { "prettierd" },
          typescript = { "prettierd" },
          javascriptreact = { "prettier" },
          typescriptreact = { "prettier" },
          css = { "prettier" },
          html = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
          json = { "jq" },
        },

        format_on_save = {
          -- These options will be passed to conform.format()
          timeout_ms = 1000,
          async = false,
          lsp_fallback = true,
        },
      })

      require("mason").setup({
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
          },
        },
      })

      require("mason-tool-installer").setup({
        ensure_installed = vim.tbl_keys(stylers),
        automatic_installation = true,
      })
      require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_keys(servers),
        automatic_installation = true, -- not the same as ensure_installed
        handlers = {
          function(server_name)
            local server = servers[server_name] or {}
            server.capabilities = vim.tbl_deep_extend("force", {}, capabilities, server.capabilities or {})
            require("lspconfig")[server_name].setup(server)
          end,
        },
      })
      require("lspsaga").setup({})

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { desc = "LSP: " .. desc })
          end

          local bufferMap = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
          end

          map("[d", "<Cmd>Lspsaga diagnostic_jump_prev<CR>", "Jump to previous diagnostic")
          map("]d", "<Cmd>Lspsaga diagnostic_jump_next<CR>", "Jump to next diagnostic")

          bufferMap("gd", "<Cmd>Lspsaga goto_definition<CR>", "Goto definition")
          bufferMap("gO", require("telescope.builtin").lsp_document_symbols, "Get document symbols")
          bufferMap("K", vim.lsp.buf.hover, "Describe Type")
          map("<Leader>.", "<Cmd>Lspsaga code_action<CR>", "Code action")
          map("<leader>ld", "<Cmd>Lspsaga show_buf_diagnostics<CR>", "Show diagnostics")
          map("<leader>lF", "<Cmd>Lspsaga finder<CR>", "LSP finder")
          map("<leader>lr", "<Cmd>Lspsaga rename<CR>", "rename")
          map("<leader>lR", require("telescope.builtin").lsp_references, "goto references")

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client.server_capabilities.documentHighlightProvider then
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
              buffer = event.buf,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
              buffer = event.buf,
              callback = vim.lsp.buf.clear_references,
            })

            -- vim.opt.updatetime = 1000
          end

          if client.name == "ts_ls" then
            client.server_capabilities.documentFormattingProvider = false
          end
        end,
      })
    end,
  },
  {
    "terrortylor/nvim-comment",
    config = function()
      require("nvim_comment").setup()
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    config = function()
      require("nvim-treesitter").setup()

      require("nvim-treesitter").install({
        "javascript",
        "typescript",
        "tsx",
        "css",
        "styled",
      })
    end,
  },
  {
    "catgoose/nvim-colorizer.lua",
    event = "BufReadPre",
    opts = { parsers = { css = true } },
  },
}
