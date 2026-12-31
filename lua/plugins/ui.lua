-- ------------------------------------------------- UI -------------------------------------------------
-- User interface and visual-style plugins.
-- Mission: Editor look and interface (colorscheme, statusline, key hints, window resizing, indent/color guides, markdown rendering).
return {
    -- Inline color highlighting: shows background color for color codes (#RRGGBB, rgb(), etc.)
    {
        -- dir = "/home/stilux/Data/workspace/neovim-plugins/witch-colors",
        "sontungexpt/witch-colors",
        priority = 10000,
        lazy = false,
        opts = {
            -- parsers = {
            --     hex = {
            --         config = {
            --             short = true
            --         }
            --     }
            -- },
            -- providers = {
            --     lsp = {
            --         enabled = true,
            --     },
            -- },
        },
    },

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
                ["gitsigns"] = {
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

    -- Keymap hint layer
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            --- "classic" | "modern" | "helix"
            preset = "modern",
            delay = 300,
            win = {
                border = "single",
            },
            spec = {
                {
                    mode = { "n", "x" },
                    { "[", group = "prev" },
                    { "]", group = "next" },
                    { "g", group = "goto" },
                    { "gr", group = "lsp" },
                    { "z", group = "fold" },
                    { "<leader>d", group = "debug" },
                    { "<leader>f", group = "file/find" },
                    { "<leader>g", group = "git" },
                },
                {
                    mode = "o",
                    { "[", group = "prev" },
                    { "]", group = "next" },
                    { "g", group = "goto" },
                },
            },
        },
    },

    -- Smart window resizing: resize windows with arrow keys
    {
        dir = "/home/stilux/Data/workspace/neovim-plugins/smart-resizing",
        -- "sontungexpt/smart-resizing",
        lazy = false,
        opts = {},
    },

    -- Indent guides
    -- {
    -- 	"lukas-reineke/indent-blankline.nvim",
    -- 	event = "User FirstFileReady",
    -- 	main = "ibl",
    -- 	opts = {
    -- 		indent = {
    -- 			char = "│",
    -- 		},
    -- 		scope = {
    -- 			char = "│",
    -- 			show_start = false,
    -- 		},
    -- 		exclude = {
    -- 			filetypes = { "alpha", "dashboard", "Trouble", "lazy", "NvimTree", "mason" },
    -- 		},
    -- 	},
    -- 	config = function(_, opts)
    -- 		local hooks = require("ibl.hooks")
    -- 		hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
    -- 		require("ibl").setup(opts)
    -- 	end,
    -- },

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
