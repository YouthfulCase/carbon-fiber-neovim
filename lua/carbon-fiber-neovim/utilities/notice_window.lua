local api 	= vim.api;
local wo	= vim.wo;

local global_styles = require "carbon-fiber-neovim.globals.global_styles";

local notice_window = {};

notice_window.m_opts = {
	relative 		= "editor",
	width			= 40,
	height			= 10,
	row				= 0,
	col				= 0,
	anchor			= "NW",
	border			= "single",
	focusable		= true,
	zindex			= 50
};

notice_window.m_cur_window = nil;

function notice_window.copy_default_opts(_opts)
	for i, v in pairs(notice_window.m_opts) do
		_opts[i] = v;
	end
end

function notice_window.show(buf, _opts)
	local last_win = notice_window.m_cur_window;
	if last_win then 
		if api.nvim_win_is_valid(last_win) then
			api.nvim_win_close(last_win, true);
		end
		notice_window.m_cur_window = nil;
	end
	
	local _opts = _opts or notice_window.m_opts;
	notice_window.m_cur_window = api.nvim_open_win(buf, true, _opts);
	wo[notice_window.m_cur_window].winhl = string.format(
		"NormalFloat:%s,FloatBorder:%s",
		"notice_window",
		"notice_window_border"
	);
	wo[notice_window.m_cur_window].numberwidth = 1;
end

function notice_window.init()
	api.nvim_create_autocmd("WinLeave", {
		callback = function()
			local win_id = api.nvim_get_current_win();
			local config = api.nvim_win_get_config(win_id);
			if config.relative ~= "" then
				api.nvim_win_close(win_id, true);
			end
		end
	});
end

return notice_window;
