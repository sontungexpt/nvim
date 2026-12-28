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

            local mr = require("mason-registry")
            mr:on("package:install:success", function()
                vim.defer_fn(function()
                    -- Trigger FileType event to possibly load this newly installed tool/server
                    vim.api.nvim_exec_autocmds("FileType", {
                        buf = vim.api.nvim_get_current_buf(),
                    })
                end, 100)
            end)

            mr.refresh(function()
                for _, tool in ipairs(opts.ensure_installed or {}) do
                    local p = mr.get_package(tool)
                    if not p:is_installed() then
                        p:install()
                    end
                end
            end)
        end,
    },
}
