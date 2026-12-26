-- ------------------------------------------------- Appearance -------------------------------------------------
-- Theme, colorscheme, statusline, and in-buffer presentation plugins.
-- Mission: Control how the editor looks (themes, statusline, in-buffer rendering).
return {
	{
		"sontungexpt/witch-line",
		lazy = false,
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
		opts = {
			auto_theme = false,
		},
	},
	{
		-- "sontungexpt/witch",
		dir = "/home/stilux/Data/workspace/neovim-plugins/witch",
		priority = 1000,
		lazy = false,
		opts = {
			modules = {
				["url-open"] = {
					enabled = true,
				},
			},
		},
	},

	-- Color hex highlighting: shows background color for color codes (#RRGGBB, rgb(), etc.)
	{
		dir = "/home/stilux/Data/workspace/neovim-plugins/witch-colors",
		-- "sontungexpt/witch-colors",
		lazy = false,
		opts = {
			-- parsers = false,
			-- providers = {
			-- lsp = {
			-- 	enabled = true,
			-- },
			-- },
		},
	},

	-- Markdown presentation: renders markdown inside the buffer
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = "markdown",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
		opts = {},
	},
}
