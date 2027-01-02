local vim = vim
local api, set = vim.api, vim.keymap.set
local autocmd = api.nvim_create_autocmd

local M = {}

local group = api.nvim_create_augroup("__core_keymap__", { clear = true })

-- Reusable native keymap options.
--- @type vim.keymap.set.Opts
local expr = { expr = true }
-- local nowait_expr = { expr = true, nowait = true }
-- local nowait = { nowait = true }
-- local remap = { remap = true }
-- local silent = { silent = true }

local safe_require = function(name) return require("utils.saferequire")(name) end

M.setup = function()
    vim.schedule(function()
        --Save file as the traditional way
        set({ "n", "i", "v", "c" }, "<C-s>", "<cmd>write<cr>", { desc = "Save file" })

        -- Remap for dealing with word wrap
        set({ "n", "x" }, "k", 'v:count || mode(1)[0:1] == "no" ? "k" : "gk"', expr)
        set({ "n", "x" }, "j", 'v:count || mode(1)[0:1] == "no" ? "j" : "gj"', expr)
        set({ "n", "v" }, "<Up>", 'v:count || mode(1)[0:1] == "no" ? "k" : "gk"', expr)
        set({ "n", "v" }, "<Down>", 'v:count || mode(1)[0:1] == "no" ? "j" : "gj"', expr)

        set("i", "<C-j>", "<Down>")
        set("i", "<C-k>", "<Up>")
        set("i", "<C-l>", "<Right>")
        set("i", "<C-h>", "<Left>")

        -- When you press i, automatically indent to the appropriate position
        -- map("n", "i", [[strlen(getline('.')) == 0 ? '_cc' : 'i']], 7)
        set("n", "i", function()
            local bufnr = api.nvim_get_current_buf()
            local buf_opts = { buf = bufnr }
            if api.nvim_get_option_value("buftype", buf_opts) == "" and api.nvim_get_current_line() == "" then
                local modified = api.nvim_get_option_value("modified", buf_opts)
                api.nvim_input("_cc")
                if not modified then
                    vim.defer_fn(function()
                        if api.nvim_buf_is_valid(bufnr) then api.nvim_set_option_value("modified", false, buf_opts) end
                    end, 1)
                end
                return
            end
            api.nvim_command("startinsert")
        end, { desc = "Insert (auto-indent on empty line)" })

        -- Delete empty lines without writing to registers
        set("n", "dd", [[match(getline('.'), '^\\s*$') != -1 ? '"_dd' : "dd"]], expr)
        set("n", "dx", "x")

        -- Delete empty lines without writing to registers
        set("n", "x", [[col('.') == 1 && match(getline('.'), '^\\s*$') != -1 ? '"_dd$' : '"_x']], expr)
        set("n", "X", [[col('.') == 1 && match(getline('.'), '^\\s*$') != -1 ? '"_dd$' : '"_X']], expr)

        -- -- inspect colors
        -- map("n", "<M-C>", "<cmd>Inspect<cr>")

        -- Preserve the yank register when pasting over a Visual selection.
        set("x", "P", "P")
        -- Delete the selection into the black-hole register before pasting,
        -- preserving the previously yanked content for repeated pastes.
        set("x", "p", '"_dP')

        -- Indent lines with tab in visual mode
        set("x", "<Tab>", ">gv|")
        set("x", "<S-Tab>", "<gv")
        set("n", "<Tab>", ">>_")
        set("n", "<S-Tab>", "<<_")

        set("n", "]b", "<cmd>bnext<cr>")
        set("n", "[b", "<cmd>bNext<cr>")

        --Go to the current path
        set({ "n", "v" }, "cd", "<cmd>cd %:p:h<cr>:pwd<cr>")

        --Close Buffer
        -- set({ "n", "v" }, "Q", function()
        -- 	local buf = api.nvim_get_current_buf()
        -- 	if api.nvim_buf_is_valid(buf) and api.nvim_get_option_value("modified", { buf = buf }) then
        -- 		require("utils.notify").warn("Buffer is modified, please save it first.")
        -- 	else
        -- 		api.nvim_buf_delete(buf, {})
        -- 	end
        -- end)

        --Clean searching
        set({ "n", "v" }, "C", "<cmd>noh<cr>:set ignorecase<cr>")

        -- Resize Buffer
        local resizer_opts = { behavior = "edge-mirrored" }
        set("n", "<A-l>", function() safe_require("smart-resizing").increase("width", resizer_opts) end,
            { desc = "Increase window width" })
        set("n", "<A-h>", function() safe_require("smart-resizing").decrease("width", resizer_opts) end,
            { desc = "Decrease window width" })

        set("n", "<A-j>", function() safe_require("smart-resizing").increase("height", resizer_opts) end,
            { desc = "Increase window height" })
        set("n", "<A-k>", function() safe_require("smart-resizing").decrease("height", resizer_opts) end,
            { desc = "Decrease window height" })

        --Make all windows (almost) equally high and wide
        set("n", "=", "<C-W>=")

        --Change the layout to horizontal
        set("n", "gv", "<C-w>t<C-w>H", { desc = "Move current window to vertical split" })
        --Change the layout to vertical
        set("n", "gs", "<C-w>t<C-w>K", { desc = "Move current window to horizontal split" })

        -- -- Split horizontally
        -- set("n", "<A-s>", "<C-w>s")
        -- -- Split vertically
        -- set("n", "<A-v>", "<C-w>v")
        -- --
        -- Move between windows
        -- set("n", "<C-h>", "<C-w>h")
        -- set("n", "<C-j>", "<C-w>j")
        -- set("n", "<C-k>", "<C-w>k")
        -- set("n", "<C-l>", "<C-w>l")

        --Swap up one row
        set("n", "<A-Up>", "<cmd>m .-2<CR>==")
        set("v", "<A-Up>", "<cmd>m '<-2<CR>gv=gv")

        --Swap down one row
        set("n", "<A-Down>", "<cmd>m .+1<CR>==")
        set("v", "<A-Down>", "<cmd>m '>+1<CR>gv=gv")

        ------------------------------ url-open ------------------------------
        -- set({ "n", "x" }, "gx", function() require("url-open.core").open_url_under_cursor() end)

        ------------------------------ nvimtree ------------------------------
        set({ "n", "i", "x", "c" }, "<C-b>", function()
            local filetype = api.nvim_get_option_value("filetype", { buf = 0 })
            if vim.tbl_contains({ "TelescopePrompt", "lazy", "mason" }, filetype) then
                api.nvim_cmd({ cmd = "normal", bang = true, args = { "<C-b>" } }, {})
            else
                pcall(api.nvim_command, "NvimTreeToggle")
            end
        end, { desc = "Toggle file tree" })

        --     ------------------------------ Telescope ------------------------------
        --     map({ "n", "i", "x" }, "<C-p>", "<cmd>Telescope find_files<cr>")
        --     map("n", "<leader>fb", "<cmd>Telescope buffers<cr>")
        --     map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>")
        --
        --     map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", "Telescope find string")
        --     map("n", "<C-f>", "<cmd>Telescope live_grep<cr>", "Telescope find string")
        --     map("n", "<leader>fw", "<cmd>Telescope grep_string<cr>", "Find word under cursor")

        --     ------------------------------ Todo-comments ------------------------------
        --     map("n", "<Leader>ft", "<cmd>TodoTelescope<cr>", "Telescope find todo comments")
        --
        --     map("n", "<leader>fd", "<cmd>Telescope diagnostics<cr>")
        --     map("n", "<leader>fc", "<cmd>Telescope command_history<cr>", "Find command history")

        --     ------------------------------ Todo-comments ------------------------------
        --     map("n", "<Leader>ft", "<cmd>TodoTelescope<cr>", "Find todo comments")
        --
        ------------------------------ Git conflict ------------------------------
        -- set("n", "<Leader>qfc", "<cmd>GitConflictListQf<cr>", { desc = "List git conflicts (quickfix)" })

        --         set("n", "[t", function()
        --             safe_require("todo-comments").jump_prev()
        --         end, { desc = "Previous TODO comment" })
        --
        --         set("n", "]t", function()
        --             safe_require("todo-comments").jump_next()
        --         end, { desc = "Next TODO comment" })
        --
        --         set("n", "[T", function()
        --             safe_require("todo-comments").jump_prev { keywords = { "ERROR", "WARNING" } }
        --         end, { desc = "Previous TODO (error/warn)" })
        --
        --         set("n", "]T", function()
        --             safe_require("todo-comments").jump_next { keywords = { "ERROR", "WARNING" } }
        --         end, { desc = "Next TODO (error/warn)" })

        ------------------------------ ccc ------------------------------
        -- set({ "n", "i" }, "<A-c>", "<cmd>CccPick<cr>", { desc = "Pick color" })

        ------------------------------ ufo ------------------------------
        -- set("n", "zR", "<cmd>lua require('ufo').openAllFolds()<CR>", { desc = "Open all folds" })
        -- set("n", "zr", "<cmd>lua require('ufo').openFoldsExceptKinds()<CR>", { desc = "Open folds (except kinds)" })
        -- set("n", "zM", "<cmd>lua require('ufo').closeAllFolds()<CR>", { desc = "Close all folds" })
        -- set("n", "zm", "<cmd>lua require('ufo').closeFoldsWith()<CR>", { desc = "Close folds (by kind)" })

        ------------------------------ Bufferline ------------------------------
        -- map("n", "<Space>", "<Cmd>exe 'BufferLineGoToBuffer ' . v:count1<CR>")

        --------------------------------------- dap ---------------------------------------
        set("n", "<leader>du", function() safe_require("dapui").toggle() end, { desc = "Toggle DAP UI" })
        set("n", "<leader>db", function() safe_require("dap").toggle_breakpoint() end, { desc = "Toggle breakpoint" })
        set("n", "<leader>di", function() safe_require("dap").step_into() end, { desc = "Step into" })
        set("n", "<leader>do", function() safe_require("dap").step_over() end, { desc = "Step over" })
        set("n", "<leader>dc", function() safe_require("dap").continue() end,
            { desc = "Continue / start debugging" })
        set("n", "<leader>dd", function() safe_require("dap").disconnect() end, { desc = "Disconnect debugger" })
        set("n", "<F11>", function() safe_require("dap").step_into() end, { desc = "Step into" })
        set("n", "<F12>", function() safe_require("dap").step_over() end, { desc = "Step over" })
        set("n", "<F5>", function() safe_require("dap").continue() end, { desc = "Continue / start debugging" })
        set("n", "<F4>", function() safe_require("dap").disconnect() end, { desc = "Disconnect debugger" })
        set("n", "<Leader>dr", function() safe_require("dap").repl.open() end, { desc = "Open DAP REPL" })
        set("n", "<Leader>dl", function() safe_require("dap").run_last() end, { desc = "Run last debug session" })
        set(
            { "n", "v" },
            "<Leader>dh",
            function() safe_require("dap.ui.widgets").hover() end,
            { desc = "Dap hover widgets" }
        )
        set(
            { "n", "v" },
            "<Leader>dp",
            function() safe_require("dap.ui.widgets").preview() end,
            { desc = "Dap preview widgets" }
        )
        set(
            "n",
            "<Leader>df",
            function() safe_require("dap.ui.widgets").centered_float(safe_require("dap.ui.widgets").frames) end,
            { desc = "Show debug frames" }
        )
        set(
            "n",
            "<Leader>ds",
            function() safe_require("dap.ui.widgets").centered_float(safe_require("dap.ui.widgets").scopes) end,
            { desc = "Show debug scopes" }
        )

        ------------------------------ fff ------------------------------
        set("n", "<C-p>", function() safe_require("fff").find_files() end, { desc = "Find files" })
        set("n", "<leader>fg", function() safe_require("fff").live_grep() end, { desc = "Live grep (project)" })
        set(
            { "n", "x" },
            "<leader>fw",
            function() safe_require("fff").live_grep_under_cursor() end,
            { desc = "Grep word under cursor / selection" }
        )

        ------------------------------ Snacks ------------------------------
        -- Flash
        set({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Jump to target (Flash)" })
        set({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash Treesitter selection" })
        set("o", "r", function() require("flash").remote() end, { desc = "Remote jump (Flash)" })
        set({ "o", "x" }, "R", function() require("flash").treesitter_search() end,
            { desc = "Treesitter search (Flash)" })

        -- Picker
        -- set("n", "<C-p>", function() safe_require("snacks").picker.files() end, { desc = "Find files" })
        --     map("n", "<leader>f", function() safe_require("snacks").picker.files() end, { desc = "Find files" })
        --     map("n", "<leader>g", function() safe_require("snacks").picker.grep() end, { desc = "Live grep (project)" })
        --     map("n", "<leader>b", function() safe_require("snacks").picker.buffers() end, { desc = "Find buffers" })
        --     map("n", "<leader>h", function() safe_require("snacks").picker.help() end, { desc = "Search help tags" })
        --     map("n", "<leader>c", function() safe_require("snacks").picker.commands() end, { desc = "Search commands" })
        --

        -- Terminal
        set({ "n", "t" }, "<C-t>", function() require("core.keymap.terminal").toggle() end, { desc = "Toggle terminal" })

        -- Keep window movement consistent with normal mode
        -- TRADEOFF: If you use this, the default <C-w> deletion behavior of terminal will be overridden.
        set("t", "<C-w>", function()
            local key = vim.fn.getcharstr()
            if (key == "h" or key == "j" or key == "k" or key == "l") and vim.fn.winnr(key) ~= vim.fn.winnr() then
                return "<C-\\><C-n><C-w>" .. key
            end
            return ""
        end, { expr = true, desc = "Window move" })
    end)
end

local fast_escape
fast_escape = vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter", "TermEnter" }, {
    group = group,
    once = true,
    callback = function()
        api.nvim_del_autocmd(fast_escape)
        require("core.keymap.fast-escape").setup { sequence = "jk" }
    end,
})

autocmd("LspAttach", {
    group = group,
    desc = "LSP Keymaps",
    callback = function(args)
        local lsp = vim.lsp
        local client = lsp.get_client_by_id(args.data.client_id)
        if not client then return end

        local bufnr = args.buf
        local function buf_map(mode, lhs, rhs, desc) set(mode, lhs, rhs, { buffer = bufnr, desc = desc }) end

        -- No Neovim builtin LSP mapping for definition/declaration (gd/gD are Vim declaration motions), so map them.
        buf_map("n", "gd", lsp.buf.definition, "Go to definition")
        buf_map("n", "gD", lsp.buf.declaration, "Go to declaration")

        -- builtin
        -- buf_map("n", "K", lsp.buf.hover, "Hover")
        -- buf_map("i", "<C-s>", lsp.buf.signature_help, "Signature Help")
        -- buf_map({ "n", "v" }, "gra", lsp.buf.code_action, "Code Action")
        -- buf_map("n", "grn", lsp.buf.rename, "Rename")
        -- buf_map("n", "grr", lsp.buf.references, "References")
        -- buf_map("n", "gri", lsp.buf.implementation, "Implementation")
        -- buf_map("n", "grt", lsp.buf.type_definition, "Type Definition")
        -- buf_map("n", "gO", lsp.buf.document_symbol, "Document Symbols")

        -- builtin
        -- buf_map("n", "<C-w>d", vim.diagnostic.open_float, "Diagnostic Float")
        -- buf_map("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, "Next Diagnostic")
        -- buf_map("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, "Prev Diagnostic")
        -- buf_map("n", "]D", function() vim.diagnostic.jump({ count = math.huge, wrap = false }) end, "Last Diagnostic")
        -- buf_map("n", "[D", function() vim.diagnostic.jump({ count = -math.huge, wrap = false }) end, "First Diagnostic")

        buf_map(
            "n",
            "]e",
            function()
                vim.diagnostic.jump {
                    count = vim.v.count1,
                    severity = vim.diagnostic.severity.ERROR,
                }
            end,
            "Diagnostic: Next Error"
        )
        buf_map(
            "n",
            "[e",
            function()
                vim.diagnostic.jump {
                    count = -vim.v.count1,
                    severity = vim.diagnostic.severity.ERROR,
                }
            end,
            "Diagnostic: Previous Error"
        )

        buf_map(
            "n",
            "]w",
            function()
                vim.diagnostic.jump {
                    count = vim.v.count1,
                    severity = vim.diagnostic.severity.WARN,
                }
            end,
            "Diagnostic: Next Warning"
        )
        buf_map(
            "n",
            "[w",
            function()
                vim.diagnostic.jump {
                    count = -vim.v.count1,
                    severity = vim.diagnostic.severity.WARN,
                }
            end,
            "Diagnostic: Previous Warning"
        )

        -- JDTLS
        if vim.api.nvim_get_option_value("filetype", { buf = bufnr }) == "java" and client.name == "jdtls" then
            local ok, jdtls = pcall(require, "jdtls")
            if not ok then return end

            buf_map("n", "gro", jdtls.organize_imports, "Organize imports")

            -- Rarely used (JDTLS)
            -- buf_map("v", "grv", jdtls.extract_variable, "Extract Variable")
            -- buf_map("v", "grc", jdtls.extract_constant, "Extract Constant")
            -- buf_map("v", "grm", jdtls.extract_method, "Extract Method")
            -- buf_map("n", "grC", jdtls.test_class, "Test Class")
            -- buf_map("n", "grM", jdtls.test_nearest_method, "Test Nearest Method")
            -- buf_map("n", "gru", jdtls.update_project_config, "Update Project Config")
        end
    end,
})

autocmd("User", {
    group = group,
    pattern = { "GitConflictsDetected", "GitConflictsResolved" },
    callback = function(ev)
        local keys = {
            { "]c",          "<cmd>GitConflicts jump next<CR>",        desc = "Conflict: next" },
            { "[c",          "<cmd>GitConflicts jump prev<CR>",        desc = "Conflict: previous" },
            { "<leader>gco", "<cmd>GitConflicts resolve ours<CR>",     desc = "Conflict: keep ours" },
            { "<leader>gct", "<cmd>GitConflicts resolve theirs<CR>",   desc = "Conflict: keep theirs" },
            { "<leader>gcb", "<cmd>GitConflicts resolve both<CR>",     desc = "Conflict: keep both" },
            { "<leader>gcB", "<cmd>GitConflicts resolve base<CR>",     desc = "Conflict: keep base" },
            { "<leader>gc0", "<cmd>GitConflicts resolve none<CR>",     desc = "Conflict: keep none" },
        }

        local event = ev.match
        for _, key in ipairs(keys) do
            if event == "GitConflictsDetected" then
                vim.keymap.set("n", key[1], key[2], { buffer = ev.data.buf, silent = true, desc = key.desc })
            else
                pcall(vim.keymap.del, "n", key[1], { buffer = ev.data.buf })
            end
        end
    end,
})

M.gitsigns = function(bufnr)
    local gs = require("gitsigns")

    local function buf_map(mode, lhs, rhs, desc)
        set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    -- Hunk navigation (fallback to Vim diff jumps in diff mode)
    buf_map("n", "]g", function()
        if vim.wo.diff then
            api.nvim_cmd({ cmd = "normal", bang = true, args = { "]c" } }, {})
        else
            gs.nav_hunk("next")
        end
    end, "Next Git hunk")
    buf_map("n", "[g", function()
        if vim.wo.diff then
            api.nvim_cmd({ cmd = "normal", bang = true, args = { "[c" } }, {})
        else
            gs.nav_hunk("prev")
        end
    end, "Previous Git hunk")

    -- Actions (keep frequent ones; use :Gitsigns for the rest)
    buf_map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
    buf_map("x", "<leader>gs", function()
        gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage selection")
    buf_map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
    buf_map("x", "<leader>gr", function()
        gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset selection")
    buf_map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
    buf_map("n", "<leader>gb", gs.toggle_current_line_blame, "Toggle line blame")
end

autocmd({ "BufWinEnter", "CmdwinEnter" }, {
    group = group,
    desc = "Make q close special buffers",
    callback = function(args)
        if args.event == "BufWinEnter"
            and not vim.list_contains({ "help", "nofile", "quickfix" }, vim.bo[args.buf].buftype)
        then
            return
        end
        set("n", "q", "<cmd>close<cr>", { buffer = args.buf })
    end,
})


return M
