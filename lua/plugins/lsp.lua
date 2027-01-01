local vim = vim
local lsp = vim.lsp
-- ---------------------------------------------------- LSP ----------------------------------------------------
-- Language Server Protocol plugins.
-- Mission: LSP configuration, language-specific servers, and LSP keymaps.

return {
    {
        "folke/lazydev.nvim",
        ft = "lua",
        cmd = "LazyDev",
        ---@module 'lazydev'
        ---@type lazydev.Config
        opts = {
            library = {
                { path = "lazy.nvim",                              words = { "lazy%.nvim" } },
                -- LuaLS bundled luv types for `vim.uv` (Neovim < 0.12 only; 0.12+ ships vim.uv types)
                -- { path = "${lua_ls}/luv/library",                  words = { "vim%.uv" } },
                -- Load nvim-lspconfig's generated types for `lspconfig.settings.*` annotations.
                { path = "nvim-lspconfig/lua/lspconfig/types/lsp", words = { "lspconfig%.settings%." } },
                { path = "snacks.nvim",                            words = { "Snacks" } },
                { path = "blink.cmp",                              words = { "blink.cmp" } },
            },
        },
    },

    {
        "neovim/nvim-lspconfig",
        event = "User FirstFileReady",
        opts = {
            servers = {
                -- Official JetBrains Kotlin LSP (currently Alpha).
                kotlin_lsp = {},

                -- Python
                basedpyright = {},
                ruff = {
                    -- Let basedpyright handle hover/type information.
                    on_attach = function(client) client.server_capabilities.hoverProvider = false end,
                },

                -- Go
                gopls = {},

                -- Bash | sh
                -- bashls = {},

                -- Zsh | sh | bash
                shuck = {},

                -- C++
                clangd = {},

                -- CMake
                cmake = {},

                -- Zig
                zls = {},

                -- Biome: JS / TS / JSON / CSS diagnostics and code actions.
                biome = {},

                -- ESLint: project-specific JavaScript / TypeScript linting.
                eslint = {},

                -- CSS
                cssls = {},

                -- HTML
                html = {},

                -- JSON
                jsonls = {},

                -- Vue 3
                vue_ls = {},

                -- Tailwind CSS
                tailwindcss = {},

                -- Emmet
                emmet_ls = {
                    filetypes = {
                        "html",
                        "css",
                        "sass",
                        "scss",
                        "less",
                        "javascript",
                        "typescript",
                        "javascriptreact",
                        "typescriptreact",
                        "vue",
                        "vue-html",
                    },
                },

                -- TOML
                tombi = {},

                -- Markdown
                marksman = {},

                -- YAML
                yamlls = {},

                -- XML
                lemminx = {},

                -- Lua
                lua_ls = {
                    settings = {
                        Lua = {
                            runtime = {
                                version = "LuaJIT",
                            },
                            diagnostics = {
                                globals = { "vim" },
                            },
                            telemetry = {
                                enable = false,
                            },
                            codeLens = {
                                enable = true,
                            },
                            completion = {
                                callSnippet = "Replace",
                            },
                            doc = {
                                privateName = { "^_" },
                            },
                            hint = {
                                enable = true,
                                setType = false,
                                paramType = true,
                                paramName = "Disable",
                                semicolon = "Disable",
                                arrayIndex = "Disable",
                            },
                            workspace = {
                                checkThirdParty = false,
                                ignoreDir = {
                                    ".git",
                                    "node_modules",
                                    "dist",
                                    "build",
                                },
                                --- Comment this if you use lazydev.nvim
                                -- library = {
                                --     [vim.fn.expand("$VIMRUNTIME/lua")] = true,
                                --     [vim.fn.expand("$VIMRUNTIME/lua/vim/lsp")] = true,
                                --     [vim.fn.stdpath("data") .. "/lazy/lazy.nvim/lua/lazy"] = true,
                                --     ["${3rd}/luv/library"] = true,
                                -- },
                                -- maxPreload = 1000,
                                -- preloadFileSize = 200,
                            },
                        },
                    },
                },
            },
        },
        config = function(_, opts)
            local core_lsp = require("core.lsp")

            --- Diagnostic configuration
            core_lsp.setup_diagnostics()

            --- Base capabilities
            local capabilities = core_lsp.make_default_capabilities()

            --- Default config for all servers
            lsp.config("*", {
                capabilities = capabilities,
                on_init = function(client)
                    if client:supports_method("textDocument/semanticTokens") then
                        client.server_capabilities.semanticTokensProvider = nil
                    end
                end,
            })

            --- Apply per-server overrides and enable servers
            -- Neovim automatically merges server config with vim.lsp.config("*", ...)
            -- so we only need to call vim.lsp.config() when there are per-server overrides.
            for name, server_opts in pairs(opts.servers) do
                if server_opts ~= false then
                    if type(server_opts) == "table" and next(server_opts) ~= nil then
                        lsp.config(name, server_opts)
                    end

                    lsp.enable(name)
                end
            end
        end,
    },

    {
        "mfussenegger/nvim-jdtls",
        ft = "java",
    },

    {
        "mrcjkb/rustaceanvim",
        -- To avoid being surprised by breaking changes,
        -- I recommend you set a version range
        version = "^9",
        -- This plugin implements proper lazy-loading (see :h lua-plugin-lazy).
        -- No need for lazy.nvim to lazy-load it.
        lazy = false,
    },

    -- {
    --   "Saecki/crates.nvim",
    --   ft = { "toml" },
    --   config = function()
    --     require("crates").setup({
    --       lsp = {
    --         enabled = true,
    --         actions = true,
    --         completion = true,
    --         hover = true,
    --       },
    --       popup = {
    --         autofocus = false,
    --       },
    --     })
    --   end,
    -- },
    -- {
    --   "akinsho/flutter-tools.nvim",
    --   ft = "dart",
    --   event = "BufReadPost */pubspec.yaml",
    --   dependencies = {
    --     "nvim-lua/plenary.nvim",
    --     "stevearc/dressing.nvim",
    --   },
    --   main = "flutter-tools",
    --   opts = {
    --     ui = {
    --       border = "single",
    --     },
    --     lsp = {
    --       on_attach = function(client, bufnr) end,
    --     },
    --   },
    -- },
}
