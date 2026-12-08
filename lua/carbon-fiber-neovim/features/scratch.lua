local api = vim.api;

local notice_window = require "carbon-fiber-neovim.utilities.notice_window";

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

			local _win_opts = {};
			notice_window.copy_default_opts(_win_opts);
			_win_opts.row 		= fin_args[1];
			_win_opts.col 		= fin_args[2];
			_win_opts.width 	= fin_args[3];
			_win_opts.height 	= fin_args[4];

			notice_window.show(
				scratch.m_buf,
				_win_opts
			);
		end,
		{
			nargs = "*",
			desc = "open scratch floating window"
		}
	);
end

return scratch;
