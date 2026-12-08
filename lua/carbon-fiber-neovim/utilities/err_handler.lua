local api 	= vim.api;
local bo	= vim.bo;		

local notice_window = require "carbon-fiber-neovim.utilities.notice_window";

local err_handler = {};

err_handler.m_buf = api.nvim_create_buf(false, true);
bo[err_handler.m_buf].modifiable = false;
err_handler.m_lines = {};

function err_handler.pcall(_title, _func, ...)
	local scc, res = pcall(_func, ...);
	if not scc then 
		local _lines = err_handler.m_lines;
		local _buf = err_handler.m_buf;
		table.insert(_lines, _title);
		table.insert(_lines, res);
		bo[_buf].modifiable = true;
		api.nvim_buf_set_lines(_buf, 0, -1, true, _lines);
		bo[_buf].modifiable = false;
		notice_window.show(_buf);
	end

	return scc, res; 
end

function err_handler.push_msg(_msg)
	local _lines = err_handler.m_lines;
	local _buf = err_handler.m_buf;
	table.insert(_lines, _msg);
	bo[_buf].modifiable = true;
	api.nvim_buf_set_lines(_buf, 0, -1, true, _lines);
	bo[_buf].modifiable = false;
	notice_window.show(_buf);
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
