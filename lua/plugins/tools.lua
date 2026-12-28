-- ------------------------------------------------- Tools -------------------------------------------------
-- Small editor tool plugins.
-- Mission: Handy editor helpers (commenting, color picking, opening links).
return {
	-- Support comment
	-- {
	-- 	"numToStr/Comment.nvim",
	-- 	keys = {
	-- 		{ "gcc", mode = "n", desc = "Toggle line comment" },
	-- 		{ "gbc", mode = "n", desc = "Toggle block comment" },
	-- 		{ "gc", mode = { "n", "o", "v" }, desc = "Comment motion" },
	-- 		{ "gb", mode = { "n", "o", "v" }, desc = "Block comment motion" },
	-- 	},
	-- 	dependencies = {
	-- 		{
	-- 			"JoosepAlviste/nvim-ts-context-commentstring",
	-- 			dependencies = { "nvim-treesitter/nvim-treesitter" },
	-- 			opts = {
	-- 				enable_autocmd = false,
	-- 				config = {
	-- 					lua = "-- %s",
	-- 				},
	-- 			},
	-- 		},
	-- 	},
	-- 	opts = function()
	-- 		return {
	-- 			ignore = "^$",
	-- 			pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
	-- 		}
	-- 	end,
	-- },

	{
		"folke/ts-comments.nvim",
		event = "User FirstKeyReady",
		opts = {},
	},

	-- Color picker: pick a color and insert its value into the buffer
	{
		"uga-rosa/ccc.nvim",
		cmd = "CccPick",
		opts = {},
	},

	-- Open URLs under cursor
	{
		-- "sontungexpt/url-open",
		dir = "/home/stilux/Data/workspace/neovim-plugins/url-open",
		lazy = false,
		opts = {
			confirm = {
				-- enabled = false,
				mode = "trust_safe",
			},
		},
	},

	-- Flash: enhanced search and motion with labels (s, S, f, F, t, T, etc.)
	-- {
	--   "folke/flash.nvim",
	--   event = "VeryLazy",
	--   ---@type Flash.Config
	--   opts = {},
	--   keys = {
	--     { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
	--     { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
	--     { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
	--     { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Flash Treesitter Search" },
	--     { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
	--   },
	-- },
}
