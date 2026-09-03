local api = vim.api;

local notice_window = require "notice_window";

local scratch = {};

scratch.m_buf = api.nvim_create_buf(false, true);
scratch.m_win_args = {1, 3, 70, 35};

function scratch.init()
	api.nvim_create_user_command(
		"Scratch",
		function(_opts)
			local args = _opts.fargs;

			local fin_args = scratch.m_win_args;
			for i, v in ipairs(fin_args) do
				fin_args[i] = tonumber(args[i]) or v;
			end

			notice_window.show(
				scratch.m_buf,
				unpack(fin_args)
			);
		end,
		{
			nargs = "*",
			desc = "open scratch floating window"
		}
	);
end

return scratch;
