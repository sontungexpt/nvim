local api = vim.api

local M = {}

-- Snapshot of terminals hidden by a plain <C-t> (count == 0), used to restore the same set later.
local hidden = nil

-- Pending terminal-mode count typed as digits (because terminal buffers receive digits as input, not Vim counts).
local vcount = ""
local vcount_at = 0
local vcount_buf = nil

--- Check whether the pending terminal count has expired by Neovim's timeout rules.
--- @param now integer Current monotonic time in milliseconds (`vim.uv.now()`).
--- @return boolean expired True when `timeout` is enabled and the pending count is older than `timeoutlen`.
local function timed_out(now)
	return vim.o.timeout and (now - vcount_at) > vim.o.timeoutlen
end

-- Capture terminal-mode digit input as a pending v:count for the current terminal buffer.
-- Behavior:
-- - Digit in terminal buffer: append to pending count (resets on timeout or buffer change; "01" becomes "1").
-- - Non-digit key, non-terminal buffer, or non-single-byte key: clear pending count.
vim.on_key(function(_, typed)
	-- Ignore empty/multi-byte keys (we only care about single ASCII digits).
	if typed == "" or #typed ~= 1 then
		return
	end

	local bufnr = api.nvim_get_current_buf()
	local bufopts = { buf = bufnr }

	-- Only track digits while in a terminal buffer; anything else clears pending state.
	if typed < "0" or typed > "9" or api.nvim_get_option_value("buftype", bufopts) ~= "terminal" then
		vcount = ""
		vcount_buf = nil
		return
	end

	-- New buffer or timed-out sequence starts a fresh count (matches Neovim timeout behavior).
	local now = vim.uv.now()
	if bufnr ~= vcount_buf or (vcount ~= "" and timed_out(now)) then
		vcount = ""
	end

	-- Avoid leading-zero counts ("01" -> "1"), but keep "0".
	if vcount == "0" then
		vcount = typed
	else
		vcount = vcount .. typed
	end

	vcount_at = now
	vcount_buf = bufnr
end, api.nvim_create_namespace("terminal_toggle_count"))

--- Resolve the terminal count for the current toggle action.
--- Behavior:
--- - If Vim already has an explicit count (`v:count > 0`), use it.
--- - Else if a valid pending digit count was typed in the same terminal buffer and not timed out, use it.
--- - When a pending terminal count is used, erase those echoed digits from the terminal input.
--- - Always clear pending count state after resolving.
--- @return integer count Terminal count to toggle (0 means the default hide/restore-all action).
local function resolve_count()
	-- Prefer an explicit Vim count when present.
	local count = vim.v.count
	local bufnr = api.nvim_get_current_buf()

	-- Use captured terminal digits when there is no explicit Vim count.
	if count == 0
		and vcount ~= ""
		and vcount_buf == bufnr
		and not timed_out(vim.uv.now())
	then
		count = tonumber(vcount) or 0

		-- Erase echoed digits only from the same terminal buffer.
		local bufopts = { buf = bufnr }
		if api.nvim_get_option_value("buftype", bufopts) == "terminal" then
			local chan = api.nvim_get_option_value("channel", bufopts)
			if chan > 0 then
				api.nvim_chan_send(chan, string.rep("\127", #vcount))
			end
		end
	end

	-- Clear pending state after resolving (used or expired/invalid).
	vcount = ""
	vcount_buf = nil
	return count
end

--- Toggle Snacks terminals with count-aware hide/restore/focus behavior.
--- Behavior:
--- - count == 0 and some terminals are visible: hide all visible terminals and save them as a snapshot (including focused one).
--- - count == 0 and no terminal is visible: restore the saved snapshot (show hidden ones, focus previous focused/first), or open terminal 1.
--- - count > 0 and target terminal does not exist: create/open that terminal.
--- - count > 0 and target terminal exists but is hidden: show and focus it.
--- - count > 0 and target terminal is visible but not focused: focus it.
--- - count > 0 and target terminal is focused: hide it and focus another visible terminal (if any).
--- @param count integer Terminal count (0 = hide/restore visible set, >0 = target terminal id).
--- @return nil
local function toggle_snacks(count)
	local terms = Snacks.terminal.list()
	local curwin = api.nvim_get_current_win()

	-- count == 0: hide visible terminals (save snapshot) or restore the saved snapshot.
	if count == 0 then
		local visible = {}
		local focused = nil

		-- Collect currently visible terminals and remember which one is focused.
		for _, term in ipairs(terms) do
			if term:win_valid() then
				visible[#visible + 1] = term
				if term.win == curwin then
					focused = term
				end
			end
		end

		-- If any terminal is visible, hide them all and store the snapshot.
		if #visible > 0 then
			hidden = { terms = visible, focused = focused }
			for _, term in ipairs(visible) do
				term:hide()
			end
			return
		end

		-- No visible terminals: restore the previously hidden snapshot.
		if hidden and #hidden.terms > 0 then
			local snap = hidden
			hidden = nil

			-- Re-show terminals that were part of the snapshot.
			for _, term in ipairs(snap.terms) do
				if term.buf and api.nvim_buf_is_valid(term.buf) and not term:win_valid() then
					term:show()
				end
			end

			-- Focus the previously focused terminal, otherwise the first restored one.
			local target = nil
			if snap.focused and snap.focused:win_valid() then
				target = snap.focused
			elseif snap.terms[1] and snap.terms[1]:win_valid() then
				target = snap.terms[1]
			end

			if target then
				target:focus()
			else
				Snacks.terminal.toggle(nil, { count = 1 })
			end
			return
		end

		-- No visible terminals and no snapshot: open the default terminal.
		Snacks.terminal.toggle(nil, { count = 1 })
		return
	end

	-- count > 0: create/show, focus, or hide the selected terminal.
	local term = Snacks.terminal.get(nil, { count = count, create = false })

	-- Missing or hidden terminal: show/create it and focus it.
	if not term or not term:win_valid() then
		if term then
			term:show()
			term:focus()
		else
			Snacks.terminal.toggle(nil, { count = count })
		end
		return
	end

	-- Visible but not current: focus it.
	if term.win ~= curwin then
		term:focus()
		return
	end

	-- Current terminal: hide it, then focus another visible terminal if one remains.
	term:hide()
	for _, t in ipairs(terms) do
		if t:win_valid() then
			t:focus()
			return
		end
	end
end

--- Toggle ToggleTerm terminals with the same count-aware behavior as Snacks.
--- Behavior:
--- - count == 0 and some terminals are open: close all open terminals and save them as a snapshot (including focused one).
--- - count == 0 and no terminal is open: restore the saved snapshot (open hidden ones, focus previous focused/first), or open terminal 1.
--- - count > 0 and target terminal does not exist: create/open that terminal.
--- - count > 0 and target terminal exists but is closed: open and focus it.
--- - count > 0 and target terminal is open but not focused: focus it.
--- - count > 0 and target terminal is focused: close it and focus another open terminal (if any).
--- @param count integer Terminal count (0 = hide/restore visible set, >0 = target terminal id).
--- @return nil
local function toggle_toggleterm(count)
	local ok, terminal = pcall(require, "toggleterm.terminal")
	if not ok then
		return
	end

	local terms = terminal.get_all(true)

	-- count == 0: hide visible terminals (save snapshot) or restore the saved snapshot.
	if count == 0 then
		local visible = {}
		local focused = nil

		-- Collect currently visible terminals and remember which one is focused.
		for _, term in ipairs(terms) do
			if term:is_open() then
				visible[#visible + 1] = term
				if term:is_focused() then
					focused = term
				end
			end
		end

		-- If any terminal is visible, hide them all and store the snapshot.
		if #visible > 0 then
			hidden = { terms = visible, focused = focused }
			for _, term in ipairs(visible) do
				term:close()
			end
			return
		end

		-- No visible terminals: restore the previously hidden snapshot.
		if hidden and #hidden.terms > 0 then
			local snap = hidden
			hidden = nil

			-- Re-show terminals that were part of the snapshot.
			for _, term in ipairs(snap.terms) do
				if term.bufnr and api.nvim_buf_is_valid(term.bufnr) and not term:is_open() then
					term:open()
				end
			end

			-- Focus the previously focused terminal, otherwise the first restored one.
			local target = nil
			if snap.focused and snap.focused:is_open() then
				target = snap.focused
			elseif snap.terms[1] and snap.terms[1]:is_open() then
				target = snap.terms[1]
			end

			if target then
				target:focus()
			else
				api.nvim_cmd({ cmd = "ToggleTerm", count = 1 }, {})
			end
			return
		end

		-- No visible terminals and no snapshot: open the default terminal.
		api.nvim_cmd({ cmd = "ToggleTerm", count = 1 }, {})
		return
	end

	-- count > 0: create/show, focus, or hide the selected terminal.
	local term = terminal.get(count, true)

	-- Missing or hidden terminal: show/create it and focus it.
	if not term or not term:is_open() then
		if term then
			term:open()
			term:focus()
		else
			api.nvim_cmd({ cmd = "ToggleTerm", count = count }, {})
		end
		return
	end

	-- Visible but not current: focus it.
	if not term:is_focused() then
		term:focus()
		return
	end

	-- Current terminal: hide it, then focus another visible terminal if one remains.
	term:close()
	for _, t in ipairs(terms) do
		if t:is_open() then
			t:focus()
			return
		end
	end
end

--- Toggle the terminal with smart count behavior.
--- Resolves a terminal count (Vim count or terminal-typed digits), then delegates to Snacks or ToggleTerm.
--- @return nil
function M.toggle()
	local count = resolve_count()

	-- Prefer Snacks terminal when available.
	if Snacks and Snacks.terminal then
		toggle_snacks(count)
		return
	end

	-- Fallback for ToggleTerm users.
	toggle_toggleterm(count)
end

return M
