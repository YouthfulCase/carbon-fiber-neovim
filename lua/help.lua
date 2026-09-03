local api = vim.api;

local notice_window = require "notice_window";

local help = {};

help.m_buf 		= api.nvim_create_buf(false, true);
help.m_lines 	= {
	"ctrl+q		: quit",
	"ctrl+s		: save",
	"space		: toggle file tree"	
};
api.nvim_buf_set_lines(help.m_buf, 0, -1, true, help.m_lines);

function help.init()
	api.nvim_create_user_command(
		"Help",
		function()
			notice_window.show(help.m_buf);
		end,
		{
			desc = "open help floating window"
		}
	);
end

return help;
