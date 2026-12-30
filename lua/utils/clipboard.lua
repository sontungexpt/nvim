local vim = vim

local M = {}

--- Get the system command for copying plain text to the clipboard.
---@return string[]|nil cmd
---@return string|nil err
function M._get_text_cmd()
	if vim.fn.executable("wl-copy") == 1 then
		return { "wl-copy" }, nil
	elseif vim.fn.executable("xclip") == 1 then
		return { "xclip", "-selection", "clipboard" }, nil
	end
	return nil, "no clipboard command found (tried: wl-copy, xclip)"
end

--- Get the system command for copying/cutting file URIs to the clipboard.
---@param action? "copy"|"cut"
---@return string[]|nil cmd
---@return string|nil err
function M._get_files_cmd(action)
	local mime = action == "cut" and "x-special/gnome-copied-files" or "text/uri-list"
	if vim.fn.executable("wl-copy") == 1 then
		return { "wl-copy", "--type", mime }, nil
	elseif vim.fn.executable("xclip") == 1 then
		return { "xclip", "-selection", "clipboard", "-t", mime }, nil
	end
	return nil, "no clipboard command found (tried: wl-copy, xclip)"
end

--- Copy plain text to the system clipboard (falls back to "+ register).
---@param text string
---@param cb fun(ok: boolean)
function M.copy(text, cb)
	local cmd = M._get_text_cmd()
	if not cmd then
		vim.fn.setreg("+", text)
		cb(true)
		return
	end

	vim.system(cmd, { stdin = text, text = true }, function(res)
		vim.schedule(function()
			cb(res.code == 0)
		end)
	end)
end

--- Put file paths on the system clipboard (copy or cut).
---@param action "copy"|"cut"
---@param paths string[]
---@param cb fun(ok: boolean)
function M.files(action, paths, cb)
	local cmd = M._get_files_cmd(action)
	if not cmd then
		M.copy(table.concat(paths, "\n"), cb)
		return
	end

	local uris = {}
	for i, path in ipairs(paths) do
		uris[i] = vim.uri.from_fname(vim.fs.abspath(path))
	end
	local payload = table.concat(uris, "\n") .. "\n"
	if action == "cut" then
		payload = "cut\n" .. payload
	end

	vim.system(cmd, { stdin = payload, text = true }, function(res)
		vim.schedule(function()
			cb(res.code == 0)
		end)
	end)
end

return M
