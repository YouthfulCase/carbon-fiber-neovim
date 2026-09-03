local api 		= vim.api;

local notice_window = require "notice_window";

local err_handler = {};

err_handler.m_buf 	= api.nvim_create_buf(false, true);
err_handler.m_lines = {};

function err_handler.pcall(_title, _func, ...)
	local scc, res = pcall(_func, ...);
	if not scc then 
		table.insert(err_handler.m_lines, _title);
		table.insert(err_handler.m_lines, res);
		api.nvim_buf_set_lines(err_handler.m_buf, 0, -1, true, err_handler.m_lines);
		notice_window.show(err_handler.m_buf);
	end

	return scc, res; 
end

function err_handler.push_msg(_msg)
	table.insert(err_handler.m_lines, _msg);
	api.nvim_buf_set_lines(err_handler.m_buf, 0, -1, true, err_handler.m_lines);
	notice_window.show(err_handler.m_buf);
end

function err_handler.init()
	api.nvim_create_user_command(
		"Err",
		function()
			notice_window.show(err_handler.m_buf);
		end,
		{
			desc = "open error floating window"
		}
	)
end

return err_handler;
