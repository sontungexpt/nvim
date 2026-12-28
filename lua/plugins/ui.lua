-- ------------------------------------------------- UI -------------------------------------------------
-- User interface and visual-identity plugins.
-- Mission: Editor look and interface (colorscheme, statusline, UI elements, visual guides, markdown rendering).
return {
	-- Colorscheme
	{
		-- "sontungexpt/witch",
		dir = "/home/stilux/Data/workspace/neovim-plugins/witch",
		priority = 1000,
		lazy = false,
		opts = {
			modules = {
				["mason"] = {
					enabled = true,
				},
				["mason-scout"] = {
					enabled = true,
				},
				["url-open"] = {
					enabled = true,
				},
			},
		},
	},

	-- Statusline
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

	-- File tree explorer
	{
		"nvim-tree/nvim-tree.lua",
		cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeRefresh", "NvimTreeFindFile" },
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {},
	},

	-- File finder / picker
	{
		"dmtrKovalenko/fff.nvim",
		build = function()
			require("fff.download").download_or_build_binary()
		end,
		lazy = false, -- the plugin lazy-initialises itself
		opts = {
			layout = {
				prompt_position = "top",
			},
			keymaps = {
				move_up = { "<Up>", "<C-k>" },
				move_down = { "<Down>", "<C-j>" },
			},
		},
	},

	-- Keymap hint layer
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			win = {
				border = "single",
			},
		},
	},

	-- Smart window resizing: resize windows with arrow keys
	{
		-- dir = "/home/stilux/Data/workspace/neovim-plugins/smart-resizing",
		"sontungexpt/smart-resizing",
		lazy = false,
		opts = {},
	},

	-- Indent guides
	{
		"lukas-reineke/indent-blankline.nvim",
		event = "User FirstFileReady",
		main = "ibl",
		opts = {
			indent = {
				char = "│",
			},
			scope = {
				char = "│",
				show_start = false,
			},
			exclude = {
				filetypes = { "alpha", "dashboard", "Trouble", "lazy", "NvimTree", "mason" },
			},
		},
		config = function(_, opts)
			local hooks = require("ibl.hooks")
			hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
			require("ibl").setup(opts)
		end,
	},

	-- Inline color highlighting: shows background color for color codes (#RRGGBB, rgb(), etc.)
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
