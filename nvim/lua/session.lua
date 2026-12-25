local session_file = vim.fn.expand("~/.local/share/nvim/session.vim")
vim.fn.mkdir(vim.fn.fnamemodify(session_file, ":h"), "p")

vim.opt.sessionoptions = { "buffers", "curdir", "folds", "help", "tabpages", "winsize", "globals" }

local use_session = vim.fn.argc(-1) == 0
local ready = false

vim.api.nvim_create_autocmd("StdinReadPre", {
	callback = function()
		use_session = false
	end,
})

vim.api.nvim_create_autocmd("UIEnter", {
	once = true,
	nested = true,
	callback = function()
		if use_session and vim.fn.filereadable(session_file) == 1 then
			vim.cmd("silent! source " .. vim.fn.fnameescape(session_file))
		end
		ready = true
	end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "TabEnter", "CursorHold", "FocusLost", "VimLeavePre" }, {
	callback = function()
		if ready and use_session and #vim.api.nvim_list_uis() > 0 then
			vim.cmd("silent! mksession! " .. vim.fn.fnameescape(session_file))
		end
	end,
})
