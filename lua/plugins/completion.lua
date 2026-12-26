-- ------------------------------------------------- Completion ---------------------------------------------------
-- Autocompletion and IntelliSense plugins.
-- Mission: Provide smart code completion as you type (sources, keymap, fuzzy matching).

return {
	{
		"saghen/blink.cmp",
		version = "1.*",
		dependencies = { "rafamadriz/friendly-snippets" },
		event = { "InsertEnter", "CmdlineEnter" },
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			-- Keymap configuration
			keymap = {
				-- Override default keymap
				["<C-j>"] = { "select_next", "fallback" },
				["<C-k>"] = { "select_prev", "fallback" },
				["<Up>"] = { "select_prev", "fallback" },
				["<Down>"] = { "select_next", "fallback" },
				["<CR>"] = { "accept", "fallback" },

				["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
				["<C-u>"] = { "scroll_documentation_up", "fallback" },
				["<C-d>"] = { "scroll_documentation_down", "fallback" },
				["<C-q>"] = { "hide", "fallback" },

				["<Tab>"] = { "snippet_forward", "fallback" },
				["<S-Tab>"] = { "snippet_backward", "fallback" },

				-- ['<C-f>'] = { 'show_signature', 'hide_signature', 'fallback' },

				-- Default
				-- ['<C-e>'] = { 'hide', 'fallback' },
				-- ['<CR>'] = { 'accept', 'fallback' },
				--
				-- ['<Tab>'] = { 'snippet_forward', 'fallback' },
				-- ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
				--
				-- ['<Up>'] = { 'select_prev', 'fallback' },
				-- ['<Down>'] = { 'select_next', 'fallback' },
				-- ['<C-p>'] = { 'select_prev', 'fallback_to_mappings' },
				-- ['<C-n>'] = { 'select_next', 'fallback_to_mappings' },
				--
				-- ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
				-- ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
				--
				-- ['<C-k>'] = { 'show_signature', 'hide_signature', 'fallback' },
			},

			-- Completion configuration
			completion = {
				keyword = { range = "full" },
				trigger = { prefetch_on_insert = true },
				menu = {
					-- auto_show = function(ctx) return ctx.mode ~= "default" end,
					border = "single",
					draw = {
						components = {
							kind_icon = {
								text = function(ctx)
									local icon = ctx.kind_icon
									local ok, wc = pcall(require, "witch-colors")
									if ok and ctx.item and ctx.item.source_name == "LSP" then
										local color = wc.cmp_format(ctx.item.documentation, { kind = ctx.kind })
										if color and color.abbr and color.abbr ~= "" then icon = color.abbr end
									end
									return icon .. (ctx.icon_gap or "")
								end,
								highlight = function(ctx)
									local hl = "BlinkCmpKind" .. (ctx.kind or "")
									local ok, wc = pcall(require, "witch-colors")
									if ok and ctx.item and ctx.item.source_name == "LSP" then
										local color = wc.cmp_format(ctx.item.documentation, { kind = ctx.kind })
										if color and color.abbr_hl_group then hl = color.abbr_hl_group end
									end
									return hl
								end,
							},
						},
					},
				},
				-- ghost_text = { enabled = true },
				documentation = {
					window = {
						border = "single",
					},
				},
			},

			-- Sources configuration
			sources = {
				default = { "lazydev", "lsp", "path", "snippets", "buffer" },
				providers = {
					lsp = {
						max_items = 50,
					},
					lazydev = {
						name = "LazyDev",
						module = "lazydev.integrations.blink",
						score_offset = 100,
					},
					path = {
						score_offset = 3,
						opts = {
							trailing_slash = false,
							label_trailing_slash = true,
							show_hidden_files_by_default = true,
							get_cwd = vim.fn.getcwd,
						},
					},
					buffer = {
						max_items = 5,
						min_keyword_length = 3,
						score_offset = -3,
						opts = {
							get_bufnrs = vim.api.nvim_list_bufs,
						},
					},
				},
			},

			-- Fuzzy matching
			fuzzy = {
				max_typos = function(keyword) return math.floor(#keyword / 4) end,
				sorts = { "score", "sort_text" },
			},
		},
	},
}
