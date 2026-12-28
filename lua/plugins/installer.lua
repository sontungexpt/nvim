-- ------------------------------------------------ Installer ------------------------------------------------
-- External tool installer plugins.
-- Mission: Install and manage external developer tools (LSP servers, formatters, linters, DAPs).
return {
    {
        dir = "/home/stilux/Data/workspace/neovim-plugins/mason-scout",
        -- "sontungexpt/mason-scout",
        lazy = false,
        cmd = "MasonScout",
        opts = {},
    },
    {
        "mason-org/mason.nvim",
        build = ":MasonUpdate",
        cmd = { "Mason", "MasonLog", "MasonUpdate", "MasonInstall", "MasonUninstall", "MasonUninstallAll" },
        main = "mason",
        opts = {
            ensure_installed = { "stylua", "shfmt" },
            ui = {
                -- border = "single",
                icons = {
                    package_pending = " ",
                    package_installed = " ",
                    package_uninstalled = " ",
                },
            },
        },
        config = function(_, opts)
            require("mason").setup(opts)
            require("mason-registry"):on("package:install:success", function()
                vim.defer_fn(function()
                    vim.api.nvim_exec_autocmds("FileType", {
                        buf = vim.api.nvim_get_current_buf(),
                    })
                end, 100)
            end)
        end,
    },
}
