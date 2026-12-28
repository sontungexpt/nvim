-- -------------------------------------------------- Snacks --------------------------------------------------
-- Snacks.nvim module suite.
-- Mission: Configure Snacks modules (only notifier and words enabled).
return {
    {
        "folke/snacks.nvim",
        lazy = false,
        opts = {
            words = { enabled = true },
            notifier = {
                enabled = true,
                timeout = 3000,
            },
            rename = { enabled = false },
            picker = { enabled = false },
            explorer = { enabled = false },
            image = { enabled = false },
            dashboard = { enabled = false },
            indent = { enabled = false },
            lazygit = { enabled = false },
            scope = { enabled = false },
            styles = {
                notification = {
                    wo = { wrap = true },
                },
            },
        },
    },
}
