-- ------------------------------------------------------- AI --------------------------------------------------------
-- AI-powered coding assistance plugins.
-- Mission: Provide AI autocomplete suggestions, chat, and code generation features.
return {
    -- Native Copilot inline completion (Neovim 0.12+ / 0.13+)
    {
        "neovim/nvim-lspconfig",
        opts = {
            servers = {
                copilot = {
                    handlers = {
                        didChangeStatus = function(err, res, _)
                            if err then return end
                            if res.status == "Error" then
                                require("utils.notify").error("Please use `:LspCopilotSignIn` to sign in to Copilot")
                            end
                        end,
                    },
                    on_attach = function(_, bufnr)
                        vim.lsp.inline_completion.enable(true, { bufnr = bufnr })

                        vim.keymap.set("i", "<M-Tab>", function()
                            if not vim.lsp.inline_completion.get() then
                                return "<M-Tab>"
                            end
                        end, {
                            expr = true,
                            replace_keycodes = true,
                            buffer = bufnr,
                            desc = "Accept Copilot suggestion",
                        })
                    end,
                },
            },
        },
    },

    -- {
    -- 	"zbirenbaum/copilot.lua",
    -- 	cmd = "Copilot",
    -- 	event = "InsertEnter",
    -- 	dependencies = {
    -- 		-- "copilotlsp-nvim/copilot-lsp", -- (optional) for NES functionality
    -- 	},
    -- 	opts = {
    -- 		-- panel = {
    -- 		-- 	enabled = true,
    -- 		-- 	auto_refresh = false,
    -- 		-- 	keymap = {
    -- 		-- 		jump_prev = "[[",
    -- 		-- 		jump_next = "]]",
    -- 		-- 		accept = "<CR>",
    -- 		-- 		refresh = "gr",
    -- 		-- 		open = "<M-CR>",
    -- 		-- 	},
    -- 		-- 	layout = {
    -- 		-- 		position = "bottom", -- | top | left | right | bottom |
    -- 		-- 		ratio = 0.4,
    -- 		-- 	},
    -- 		-- },
    -- 		suggestion = {
    -- 			enabled = true,
    -- 			auto_trigger = true,
    -- 			-- hide_during_completion = true,
    -- 			-- debounce = 15,
    -- 			-- max_lines = nil, -- limit suggestion to this many lines (nil = unlimited)
    -- 			-- trigger_on_accept = true,
    -- 			keymap = {
    -- 				accept = "<M-Tab>",
    -- 				-- accept_word = false,
    -- 				-- accept_line = false,
    -- 				-- next = "<M-]>",
    -- 				-- prev = "<M-[>",
    -- 				-- dismiss = "<C-]>",
    -- 				-- toggle_auto_trigger = false,
    -- 			},
    -- 		},
    -- 		-- nes = {
    -- 		-- 	enabled = false, -- requires copilot-lsp as a dependency
    -- 		-- 	auto_trigger = false,
    -- 		-- 	keymap = {
    -- 		-- 		accept_and_goto = false,
    -- 		-- 		accept = false,
    -- 		-- 		dismiss = false,
    -- 		-- 	},
    -- 		-- },
    -- 	},
    -- },

    -- MCP manager (Zed-like): manage/install MCP servers via :MCPHub, expose to CodeCompanion/ACP agents
    {
        "ravitemer/mcphub.nvim",
        cmd = { "MCPHub" },
        build = "bundled_build.lua", -- Installs/verifies the pinned mcp-hub binary
        ---@module 'mcphub'
        ---@type MCPHub.Config
        opts = {
            use_bundled_binary = true,
        },
    },

    -- ------------------------------------------------- AI choices -------------------------------------------------
    -- Best overall for Zed-like AI + ACP/CLI agents (OpenCode, Cline, Claude Code, Codex, Gemini CLI, ...):
    {
        "olimorris/codecompanion.nvim",
        cmd = {
            "CodeCompanion",
            "CodeCompanionChat",
            "CodeCompanionActions",
            "CodeCompanionCmd",
        },
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
            "ravitemer/mcphub.nvim",
        },
        opts = {
            interactions = {
                chat = {
                    adapter = "opencode", -- default: opencode | cline_cli | gemini_cli | codex | copilot_acp
                },
                inline = {
                    adapter = "opencode", -- default: opencode | cline_cli | gemini_cli | codex | copilot_acp
                },
            },
            adapters = {
                acp = {
                    -- OpenCode: install + configure opencode (`opencode acp`)
                    opencode = function()
                        return require("codecompanion.adapters").extend("opencode", {})
                    end,

                    -- Cline CLI: install cline, then run `cline auth` (`cline --acp`)
                    cline_cli = function()
                        return require("codecompanion.adapters").extend("cline_cli", {})
                    end,

                    -- Gemini CLI: install gemini (`gemini --experimental-acp`)
                    gemini_cli = function()
                        return require("codecompanion.adapters").extend("gemini_cli", {
                            defaults = {
                                auth_method = "oauth-personal", -- "oauth-personal" | "gemini-api-key" | "vertex-ai"
                            },
                            -- env = { GEMINI_API_KEY = "cmd:op read op://personal/Gemini_API/credential --no-newline" },
                        })
                    end,

                    -- Codex: install codex-acp (`codex-acp`)
                    codex = function()
                        return require("codecompanion.adapters").extend("codex", {
                            defaults = {
                                auth_method = "chatgpt", -- "chatgpt" | "api-key"
                            },
                            -- env = { OPENAI_API_KEY = "your-api-key" },
                        })
                    end,

                    -- Copilot CLI: install copilot, then run `copilot` to sign in (`copilot --acp --stdio`)
                    copilot_acp = function()
                        return require("codecompanion.adapters").extend("copilot_acp", {})
                    end,
                },
            },
            extensions = {
                mcphub = {
                    callback = "mcphub.extensions.codecompanion",
                    opts = {
                        make_tools = true,
                        show_server_tools_in_chat = true,
                        add_mcp_prefix_to_tool_names = false,
                        make_vars = true,
                        make_slash_commands = true,
                        show_result_in_chat = true,
                        acp = true, -- Auto-attach Neovim+MCP bridge to ACP adapters
                    },
                },
            },
        },
        -- Usage:
        -- :CodeCompanionChat                 (uses default adapter: opencode)
        -- :CodeCompanionChat adapter=cline_cli
        -- :CodeCompanionChat adapter=gemini_cli
        -- :CodeCompanionChat adapter=codex
        -- :CodeCompanionChat adapter=copilot_acp
    },

    -- Cursor/Avante-style sidebar diff/apply workflow (also supports ACP/providers):
    -- {
    -- 	"yetone/avante.nvim",
    -- 	event = "VeryLazy",
    -- 	build = "make", -- or platform-specific build / prebuilt binaries
    -- 	dependencies = {
    -- 		"nvim-lua/plenary.nvim",
    -- 		"MunifTanjim/nui.nvim",
    -- 	},
    -- 	opts = {
    -- 		-- provider = "claude" | "openai" | "copilot" | "ollama" | ...
    -- 	},
    -- },

    -- Folke-style AI sidekick/agent UX (good if you want tighter LazyVim/Snacks-style integration):
    -- {
    -- 	"folke/sidekick.nvim",
    -- 	opts = {},
    -- },
}
