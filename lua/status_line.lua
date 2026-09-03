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

	local modified_str = "";
	if modified then modified_str = "[+]"; end

	local branch_str = "no git";
	local dir = file_name ~= "" and vim.fn.fnamemodify(file_name, ':h') or vim.fn.getcwd();
	local branch_cmd = 'git -C ' .. vim.fn.shellescape(dir) .. ' rev-parse --abbrev-ref HEAD';
	local branch_output = vim.fn.systemlist(branch_cmd);
	if vim.v.shell_error == 0 and branch_output and branch_output[1] then
		branch_str = string.format("git:(%s)", branch_output[1]);
	end

	local style = status_line.mode_styles[mode];
	local res = string.format(
		"%%#%s# %s[%s] --%s-- %s %%* %%< %s",
		style.style,
		modified_str,
		tostring(win_id), 
		style.str, 
		branch_str,
		file_name
	);

	return res;
end
_G.status_line = status_line.render;

function status_line.init()
	opt.statusline = "%{%v:lua.status_line()%}";
end

return status_line;
