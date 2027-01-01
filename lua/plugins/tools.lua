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
		---@module 'ts-comments'
		---@type TSCommentsOptions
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
		---@module 'url-open'
		---@type url-open.Options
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
		---@module 'persistence'
		---@type Persistence.Config
		opts = {},
		config = function(_, opts)
			local persistence = require("persistence")
			persistence.setup(opts)

			local subcommands = {
				load = { run = persistence.load, desc = "Restore session (cwd)" },
				select = { run = persistence.select, desc = "Select session" },
				last = { run = function() persistence.load({ last = true }) end, desc = "Restore last session" },
				stop = { run = persistence.stop, desc = "Stop saving current session" },
			}

			vim.api.nvim_create_user_command("Persistence", function(cmd)
				local sub = subcommands[cmd.fargs[1]]
				if not sub then
					require("utils.notify").warn("Persistence: unknown subcommand `" .. tostring(cmd.fargs[1]) .. "`")
					return
				end
				sub.run()
			end, {
				nargs = 1,
				desc = "Persistence session commands",
				complete = function(arg_lead)
					local keys = vim.tbl_keys(subcommands)
					table.sort(keys)
					if arg_lead == "" then return keys end
					return vim.fn.matchfuzzy(keys, arg_lead)
				end,
			})
		end,
	},
}
