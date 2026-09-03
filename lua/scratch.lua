local api = vim.api;

local notice_window = require "notice_window";

local scratch = {};

scratch.m_buf = api.nvim_create_buf(false, true);
scratch.m_win_args = {1, 3, 70, 35};

function scratch.init()
	api.nvim_create_user_command(
		"Scratch",
		function()
			notice_window.show(
				scratch.m_buf,
				unpack(scratch.m_win_args)
			);
		end,
		{
			desc = "open scratch floating window"
		}
	);
end

return scratch;
