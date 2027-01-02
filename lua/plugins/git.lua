-- ---------------------------------------------------- Git ----------------------------------------------------
-- Version control integration plugins.
-- Mission: Git signs, blame, hunk navigation, and conflict resolution (gitsigns, git-conflict).
return {
	{
		"lewis6991/gitsigns.nvim",
		event = "User FirstGitReady",
		---@module 'gitsigns'
		---@type Gitsigns.Config
		opts = {
			signs = {
				add = { text = "+" },
				change = { text = "│" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
			},
			preview_config = {
				border = "single",
			},
			current_line_blame_opts = {
				virt_text_pos = "right_align",
				delay = 500,
				-- ignore_whitespace = false,
			},
			current_line_blame = true,
			current_line_blame_formatter = "<author>, <author_time:%d-%m-%Y> - <summary>",
			on_attach = require("core.keymap").gitsigns,
		},
	},
	{
		dir = "/home/stilux/Data/workspace/neovim-plugins/git-conflicts.nvim",
		-- "sontungexpt/witch-conflict",
		event = "User FirstGitReady",
		opts = {}
	},
}
