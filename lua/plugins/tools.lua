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
	-- 				{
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

	-- Session persistence
	{
		"folke/persistence.nvim",
		event = "BufReadPre",
		opts = {},
		config = function(_, opts)
		    local persistence = require("persistence")
			persistence.setup(opts)

			local command = {
				load = persistence.load,
				select = persistence.select,
				last = function() persistence.load({ last = true }) end,
				stop = persistence.stop,
			}

			vim.api.nvim_create_user_command("Persistence", function(opts)
				local fn = command[opts.fargs[1]]
				if not fn then
					vim.notify("Persistence: unknown subcommand `" .. tostring(opts.fargs[1]) .. "`", vim.log.levels.WARN)
					return
				end
				fn()
			end, {
				nargs = 1,
				complete = function()
					local keys = vim.tbl_keys(command)
					table.sort(keys)
					return keys
				end,
				desc = "Persistence session commands",
			})
		end,
	},
}
