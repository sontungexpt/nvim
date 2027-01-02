-- ------------------------------------------------ Installer ------------------------------------------------
-- External tool installer plugins.
-- Mission: Install and manage external developer tools (LSP servers, formatters, linters, DAPs).
return {
    {
        -- dir = "/home/stilux/Data/workspace/neovim-plugins/mason-scout",
        "sontungexpt/mason-scout",
        lazy = false,
        cmd = "MasonScout",
        ---@module 'mason-scout'
        ---@type mason-scout.Config
        opts = {},
    },
    {
        "mason-org/mason.nvim",
        build = ":MasonUpdate",
        cmd = { "Mason", "MasonLog", "MasonUpdate", "MasonInstall", "MasonUninstall", "MasonUninstallAll" },
        main = "mason",
        ---@module 'mason'
        ---@type MasonSettings
        opts = {
            install_root_dir = vim.env.MASON,
            ensure_installed = {
                "lua-language-server",
                "stylua",
                "shfmt",
            },
            ui = {
                -- border = "single",
                icons = {
                    package_pending = " ",
                    package_installed = " ",
                    package_uninstalled = " ",
                },
            },
        },
        init = function(plugin)
            vim.api.nvim_create_autocmd("User", {
                pattern = "VeryLazy",
                once = true,
                callback = function()
                    local ensure = (plugin.opts or {}).ensure_installed or {}
                    local missing, n = {}, 0
                    for i = 1, #ensure do
                        local tool = ensure[i]
                        local stat = vim.uv.fs_stat(vim.fs.joinpath(vim.env.MASON, "packages", tool))
                        if not stat or stat.type ~= "directory" then
                            n = n + 1
                            missing[n] = tool
                        end
                    end

                    if n == 0 then return end

                    local mr = require("mason-registry")
                    mr.refresh(function()
                        local opts = {}
                        for i = 1, n do
                            local tool = missing[i]
                            local p = mr.get_package(tool)
                            if not p:is_installed() and not p:is_installing() then
                                p:install(opts, function()
                                    require("utils.notify").info("Installed " .. tool, { title = "Mason" })
                                end)
                            end
                        end
                    end)
                end,
            })
        end,
        config = function(_, opts)
            require("mason").setup(opts)

            require("mason-registry"):on("package:install:success", function()
                vim.defer_fn(function()
                    -- Trigger FileType event to possibly load this newly installed tool/server
                    vim.api.nvim_exec_autocmds("FileType", {
                        buf = vim.api.nvim_get_current_buf(),
                    })
                end, 100)
            end)
        end,
    },
}
