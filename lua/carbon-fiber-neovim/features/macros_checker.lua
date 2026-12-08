local bo	= vim.bo;
local api 	= vim.api;
local fn	= vim.fn;
local opt	= vim.opt;

local notice_window = require "carbon-fiber-neovim.utilities.notice_window";

local macros_checker = {};

local reg_ranges = {
	string.byte('a', 1 ,1), string.byte('z', 1, 1)
};

local reg_types = {
	["v"] 	= "char",
	["V"]	= "row",
	["^V"]	= "column"
};

macros_checker.m_buf = api.nvim_create_buf(false, true);
bo[macros_checker.m_buf].modifiable = false;
macros_checker.m_lines = {};

local function insert_info(_name, _content, _type)
	if _content == "" then return; end

	local _lines = macros_checker.m_lines;

	table.insert(_lines, _name);
	local _tab = " ";
	table.insert(_lines, _tab .. "type:" .. reg_types[_type]);

	for line in _content:gmatch("([^\n]*)\n?") do
		table.insert(_lines, _tab .. line);
	end
end

function macros_checker.get_macros()
	macros_checker.m_lines = {};

	for i = reg_ranges[1], reg_ranges[2] do
		local reg_name = string.char(i);
		local content = fn.getreg(reg_name);
		local reg_type = fn.getregtype(reg_name);
		insert_info(reg_name, content, reg_type);
	end

	bo[macros_checker.m_buf].modifiable = true;
	api.nvim_buf_set_lines(macros_checker.m_buf, 0, -1, false, macros_checker.m_lines);
	bo[macros_checker.m_buf].modifiable = false;
end

function macros_checker.init()
	api.nvim_create_user_command(
		"Macros",
		function()
			macros_checker.get_macros();
			notice_window.show(macros_checker.m_buf);
		end,
		{
			desc = "open macros checker floating window"
		}
	)
end

return macros_checker;
