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
							if err then
								return
							end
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
}
