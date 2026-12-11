-- 跳过光标恢复的文件类型
local skip_restore_cursor_ft = {
	gitcommit = true,
	gitrebase = true,
}

-- 打开文件时, 将光标恢复至上次退出时的位置
vim.api.nvim_create_autocmd('BufWinEnter', {
	callback = function(event)
		local win, buf = event.win, event.buf
		if vim.w[win].did_restore_cursor then return end
		local filetype = vim.bo[buf].filetype
		if skip_restore_cursor_ft[filetype] then return end
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		local lcount = vim.api.nvim_buf_line_count(buf)
		if mark[1] < 1 or mark[1] > lcount then return end
		vim.api.nvim_win_set_cursor(win, mark)
		vim.w[win].did_restore_cursor = true
	end,
})
