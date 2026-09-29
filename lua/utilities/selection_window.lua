local api				= vim.api;
local wo				= vim.wo;
local bo				= vim.bo;
local keymap 			= vim.keymap;
local fn				= vim.fn;
local tbl_deep_extend 	= vim.tbl_deep_extend;

local global_styles = require "globals/global_styles";

local selection_window = {};

selection_window.m_opts = {
	relative	= "win",
	width		= 55,
	height		= 10,
	row			= 0,
	col			= 0,
	anchor		= "SE",
	border		= "single",
	focusable	= false,
	zindex 		= 60,
};

selection_window.m_buf = api.nvim_create_buf(false, true);
bo[selection_window.m_buf].modifiable = false;
selection_window.m_cur_window = nil;
selection_window.m_callback = nil;
selection_window.m_selections = nil;

function selection_window.hide()
	local last_win = selection_window.m_cur_window;
	if last_win and api.nvim_win_is_valid(last_win) then
		api.nvim_win_close(last_win, true);
	end
	selection_window.m_cur_window = nil;
	selection_window.m_callback = nil;
	selection_window.m_selections = nil;
end

selection_window.m_cur_selecting = 1;
function selection_window.select(_i)
	if not selection_window.m_selections then return; end
	_i = math.max(_i, 1);
	_i = math.min(_i, #selection_window.m_selections);
	selection_window.m_cur_selecting = _i;
	api.nvim_win_set_cursor(selection_window.m_cur_window, {_i, 0});
end

function selection_window.on_callback()
	local _i 	= selection_window.m_cur_selecting;
	local _cb 	= selection_window.m_callback;
	local _sel 	= selection_window.m_selections;
	if _cb then _cb(_sel, _i); end
end

function selection_window.show(_selections, _callback)
	local _buf = selection_window.m_buf;
	bo[_buf].modifiable = true;
	api.nvim_buf_set_lines(_buf, 0, -1, true, _selections);
	bo[_buf].modifiable = false;

	selection_window.m_callback = _callback;
	selection_window.m_selections = _selections;

	local _opts = tbl_deep_extend("force", {}, selection_window.m_opts);

	if selection_window.m_cur_window and api.nvim_win_is_valid(selection_window.m_cur_window) then
		selection_window.select(1);
		return;
	end
	selection_window.hide();
	selection_window.m_callback = _callback;

	local _src_win = api.nvim_get_current_win();
	local _src_height = fn.winheight(_src_win);
	local _src_width = fn.winwidth(_src_win);
	_opts.row = math.max(0, _src_height - 1);
	_opts.col = math.max(0, _src_width - 1);
	_opts.width = math.min(55, math.floor(_src_width * 0.6));
	_opts.height = math.min(10, math.floor(_src_height * 0.3));

	local _cur_win = api.nvim_open_win(_buf, false, _opts);
	wo[_cur_win].winhl = string.format(
		"NormalFloat:%s,FloatBorder:%s",
		"notice_window",
		"notice_window_border"
	);
	wo[_cur_win].numberwidth = 1;

	selection_window.m_cur_window = _cur_win;
	selection_window.select(1);
end

return selection_window;
