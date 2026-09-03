local api 	= vim.api;
local wo	= vim.wo;

local global_styles = require "global_styles";

local notice_window = {};

notice_window.m_opts = {
	style 			= "minimal",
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

notice_window.m_opts2 = {};
for i, v in pairs(notice_window.m_opts) do
	notice_window.m_opts2[i] = v;
end

notice_window.m_cur_window = nil;

function notice_window.show(buf, _x, _y, _w, _h)
	local last_win = notice_window.m_cur_window;
	if last_win then 
		if api.nvim_win_is_valid(last_win) then
			api.nvim_win_close(last_win, true);
		end
		notice_window.m_cur_window = nil;
	end
	
	local _opts = notice_window.m_opts;
	if _x then
		_opts = notice_window.m_opts2;
		_opts.row 		= _x;
		_opts.col 		= _y;
		_opts.width 	= _w;
		_opts.height 	= _h;
	end
	notice_window.m_cur_window = api.nvim_open_win(buf, true, _opts);
	wo[notice_window.m_cur_window].winhl = string.format(
		"NormalFloat:%s,FloatBorder:%s",
		"notice_window",
		"notice_window_border"
	);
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
