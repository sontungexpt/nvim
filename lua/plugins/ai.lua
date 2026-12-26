-- ------------------------------------------------------- AI --------------------------------------------------------
-- AI-powered coding assistance plugins.
-- Mission: Provide AI autocomplete suggestions, chat, and code generation features.
return {
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
		event = "InsertEnter",
		dependencies = {
			-- "copilotlsp-nvim/copilot-lsp", -- (optional) for NES functionality
		},
		opts = {
			-- panel = {
			-- 	enabled = true,
			-- 	auto_refresh = false,
			-- 	keymap = {
			-- 		jump_prev = "[[",
			-- 		jump_next = "]]",
			-- 		accept = "<CR>",
			-- 		refresh = "gr",
			-- 		open = "<M-CR>",
			-- 	},
			-- 	layout = {
			-- 		position = "bottom", -- | top | left | right | bottom |
			-- 		ratio = 0.4,
			-- 	},
			-- },
			suggestion = {
				enabled = true,
				auto_trigger = true,
				-- hide_during_completion = true,
				-- debounce = 15,
				-- max_lines = nil, -- limit suggestion to this many lines (nil = unlimited)
				-- trigger_on_accept = true,
				keymap = {
					accept = "<M-Tab>",
					-- accept_word = false,
					-- accept_line = false,
					-- next = "<M-]>",
					-- prev = "<M-[>",
					-- dismiss = "<C-]>",
					-- toggle_auto_trigger = false,
				},
			},
			-- nes = {
			-- 	enabled = false, -- requires copilot-lsp as a dependency
			-- 	auto_trigger = false,
			-- 	keymap = {
			-- 		accept_and_goto = false,
			-- 		accept = false,
			-- 		dismiss = false,
			-- 	},
			-- },
		},
	},
}
