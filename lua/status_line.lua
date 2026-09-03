local api = vim.api;
local opt = vim.opt;

local global_styles = require "global_styles";

local status_line = {};

status_line.mode_styles = {
	n = {
		str 	= "Normal",
		style	= "mode_normal"
	},

	i = {
		str		= "Insert",
		style	= "mode_insert"
	},

	v = {
		str 	= "Visual",
		style	= "mode_visual"
	},

	c = {
		str		= "Command",
		style	= "mode_command"
	},

	default = {
		str 	= "Unknown",
		style	= "mode_unknown"
	}
};

local mode_styles_mt = {
	__index = function(_t, _k)
		if (rawget(_t, _k)) then 
			return rawget(_t, _k);
		else 
			return rawget(_t, "default");
		end
	end
};

setmetatable(status_line.mode_styles, mode_styles_mt);

function status_line.render()
	local mode = api.nvim_get_mode().mode;
	local file_name = api.nvim_buf_get_name(0);
	local modified = api.nvim_buf_get_option(0, "modified");
	local win_id = api.nvim_get_current_win() - 1000;
	local filetype = vim.bo[0].filetype;

	if filetype == "file_tree" then
		return string.format(" [%s] File_Tree ", tostring(win_id));
	end

	local style = status_line.mode_styles[mode];
	local res = string.format(
		"%%#%s# [%s] - %s - %%* %s", 
		style.style,
		tostring(win_id), 
		style.str, 
		file_name
	);
	if modified then res = res .. "[+]"; end

	return res;
end
_G.status_line = status_line.render;

function status_line.init()
	opt.statusline = "%{%v:lua.status_line()%}";
end

return status_line;
