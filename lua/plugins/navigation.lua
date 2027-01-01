-- ----------------------------------------------- Navigation -----------------------------------------------
-- File navigation and search plugins.
-- Mission: Browse and find files quickly (tree explorer, fuzzy finder).
return {
	-- File tree explorer
	{
		"nvim-tree/nvim-tree.lua",
		cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeRefresh", "NvimTreeFindFile" },
		dependencies = { "nvim-tree/nvim-web-devicons" },
		---@module 'nvim-tree'
		---@type nvim_tree.config
		opts = {
			on_attach = function(bufnr)
				local api = require("nvim-tree.api")

				local function buf_map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "nvim-tree: " .. desc })
				end

				-- Navigation
				buf_map("n", "l", api.node.open.edit, "Open")
				buf_map("n", "<Tab>", api.node.open.preview, "Open preview")
				buf_map("n", "v", api.node.open.vertical, "Open: vertical split")
				buf_map("n", "s", api.node.open.horizontal, "Open: horizontal split")
				buf_map("n", "t", api.node.open.tab, "Open: new tab")
				buf_map("n", "P", api.node.navigate.parent, "Parent directory")
				buf_map("n", "h", api.node.navigate.parent_close, "Close directory")
				buf_map("n", "-", api.tree.change_root_to_parent, "Up")
				buf_map("n", "cd", api.tree.change_root_to_node, "CD")
				buf_map("n", "gg", api.node.navigate.sibling.first, "First sibling")
				buf_map("n", "G", api.node.navigate.sibling.last, "Last sibling")
				buf_map("n", ">", api.node.navigate.sibling.next, "Next sibling")
				buf_map("n", "<", api.node.navigate.sibling.prev, "Previous sibling")
				buf_map("n", "]c", api.node.navigate.git.next, "Next git")
				buf_map("n", "[c", api.node.navigate.git.prev, "Prev git")
				buf_map("n", "]e", api.node.navigate.diagnostics.next, "Next diagnostic")
				buf_map("n", "[e", api.node.navigate.diagnostics.prev, "Prev diagnostic")
				buf_map("n", "q", api.tree.close, "Close")
				buf_map("n", "?", api.tree.toggle_help, "Help")
				buf_map("n", "R", api.tree.reload, "Refresh")
				buf_map("n", "S", api.tree.search_node, "Search")
				buf_map("n", "W", api.tree.collapse_all, "Collapse all")
				buf_map("n", "E", api.tree.expand_all, "Expand all")
				buf_map("n", "O", api.node.run.system, "Run system")
				buf_map("n", "K", api.node.show_info_popup, "Info")

				-- File operations
				buf_map("n", "a", api.fs.create, "Create")
				buf_map("n", "r", api.fs.rename, "Rename")
				buf_map("n", "e", api.fs.rename_basename, "Rename: basename")
				buf_map("n", "u", api.fs.rename_full, "Rename: full path")
				buf_map("n", "<C-r>", api.fs.rename_sub, "Rename: omit filename")
				buf_map("n", "p", api.fs.paste, "Paste")
				buf_map("n", "dd", api.fs.trash, "Trash")
				buf_map("n", "x", api.fs.cut, "Cut")
				buf_map("n", "m", api.marks.toggle, "Toggle bookmark")
				buf_map("n", "bt", api.marks.bulk.trash, "Trash bookmarked")
				buf_map("n", "bmv", api.marks.bulk.move, "Move bookmarked")

				-- Filter
				buf_map("n", "/", api.live_filter.start, "Live filter: start")
				buf_map("n", "F", api.live_filter.clear, "Live filter: clear")
				buf_map("n", "H", api.tree.toggle_hidden_filter, "Toggle filter: dotfiles")
				buf_map("n", "I", api.tree.toggle_gitignore_filter, "Toggle filter: git ignore")
				buf_map("n", "C", api.tree.toggle_git_clean_filter, "Toggle filter: git clean")
				buf_map("n", "B", api.tree.toggle_no_buffer_filter, "Toggle filter: no buffer")
				buf_map("n", "M", api.tree.toggle_no_bookmark_filter, "Toggle filter: no bookmark")
				buf_map("n", "U", api.tree.toggle_custom_filter, "Toggle filter: custom")

				-- Copy / yank
				buf_map("n", "yp", api.fs.copy.absolute_path, "Copy absolute path")
				buf_map("n", "yr", api.fs.copy.relative_path, "Copy relative path")
				buf_map("n", "yn", api.fs.copy.filename, "Copy filename")
				buf_map("n", "yy", function()
					local node = api.tree.get_node_under_cursor()
					if not node or not node.absolute_path then return end
					api.fs.copy.node(node)

					local marks = api.marks.list()
					local paths
					if marks and #marks > 0 then
						paths = {}
						for _, mark in ipairs(marks) do
							local path = mark.absolute_path
							if path then paths[#paths + 1] = path end
						end
					else
						paths = { node.absolute_path }
					end

					local clipboard = require("utils.clipboard")
					local notify = require("utils.notify")
					clipboard.files("copy", paths, function(ok)
						if ok then
							notify.info(("Copied %d file(s) to system clipboard"):format(#paths))
						else
							notify.warn(("Failed to copy %d file(s) to system clipboard"):format(#paths))
						end
					end)
				end, "Copy file(s)")

				-- Mouse
				buf_map("n", "<2-LeftMouse>", api.node.open.edit, "Open")
				buf_map("n", "<2-RightMouse>", api.tree.change_root_to_node, "CD")
			end,
			sync_root_with_cwd = true,
			respect_buf_cwd = true,
			hijack_cursor = true,
			update_focused_file = {
				enable = true,
				update_root = true,
			},
			renderer = {
				group_empty = true,
			},
			filters = {
				git_ignored = false,
			},
			filesystem_watchers = {
				ignore_dirs = { ".git", "node_modules", ".cache", "target", "dist" },
			},
			actions = {
				open_file = {
					window_picker = { enable = false },
				},
				file_popup = {
					open_win_config = {
						border = "single",
					},
				},
			},
		},
		config = function(_, opts)
			require("nvim-tree").setup(opts)

			local prev = { new_name = "", old_name = "" } -- Prevents duplicate events
			local events = require("nvim-tree.api").events
			events.subscribe(events.Event.NodeRenamed, function(data)
				if prev.new_name ~= data.new_name or prev.old_name ~= data.old_name then
					prev = data
					Snacks.rename.on_rename_file(data.old_name, data.new_name)
				end
			end)
		end,
	},

	-- Jump/search
	{
		"folke/flash.nvim",
		event = "User FirstKeyReady",
		-- event = "VeryLazy",
		---@type Flash.Config
		opts = {},
	},

	-- File finder / picker
	{
		"dmtrKovalenko/fff.nvim",
		build = function()
			require("fff.download").download_or_build_binary()
		end,
		lazy = false, -- the plugin lazy-initialises itself
		---@module 'fff'
		---@type FffConfig
		opts = {
			prompt = "  ",
			title = " Find Files ",
			layout = {
				prompt_position = "top",
				preview_position = "right",
				border = "single",
				title_position = "center",
			},
			preview = {
				line_numbers = true,
			},
			keymaps = {
				move_up = { "<Up>", "<C-k>" },
				move_down = { "<Down>", "<C-j>" },
			},
		},
	},

	-- Search/replace
	{
		"MagicDuck/grug-far.nvim",
		cmd = { "GrugFar", "GrugFarWithin" },
		---@module 'grug-far'
		---@type grug.far.Options
		opts = {},
	},
}
