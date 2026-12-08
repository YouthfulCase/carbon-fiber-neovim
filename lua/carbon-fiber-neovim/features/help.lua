local api = vim.api;
local bo = vim.bo;

local notice_window = require "carbon-fiber-neovim.utilities.notice_window";

local help = {};

help.m_buf = api.nvim_create_buf(false, true);
help.m_lines = {
	"carbon-fiber-neovim  keybindings",
	"scroll with j/k",
	"",
	"general",
	"ctrl+q			: quit without saving",
	"ctrl+s			: save + update view",
	"sw			: split window below",
	"sd			: split window right",
	"tab			: toggle line numbers",
	"ctrl+e			: clear search highlight",
	"",
	"motion",
	"left/right		: move one character",
	"up/down		: move one line",
	"",
	"windows",
	"ctrl+left/right	: focus window sideways",
	"ctrl+up/down		: focus window up/down",
	"",
	"file tree",
	"space			: toggle file tree",
	"enter			: open or enter dir",
	"middle click		: open or enter dir",
	"ctrl+r			: refresh tree",
	"j			: enter dir, up on path",
	"a			: create file or dir",
	"d			: delete entry",
	"r			: rename entry",
	"",
	"auto pair (insert mode)",
	"\" ' ( [ { <		: insert matching pair",
	"backspace		: delete whole pair",
	"",
	"lsp (buffer keys need a server)",
	"\\			: toggle diagnostics",
	"ctrl+cr			: accept completion",
	"K			: hover documentation",
	"gd			: go to definition",
	"gr			: list references",
	"ctrl+f			: format buffer",
	"ctrl+space		: trigger completion",
	"",
	"commands",
	":Help			: keybindings window",
	":Err			: startup error log",
	":Macros			: inspect registers",
	":Scratch			: scratch window",
	"",
	"ctrl+q			: close this window",
	"focus change		: also closes it"
};
api.nvim_buf_set_lines(help.m_buf, 0, -1, true, help.m_lines);
bo[help.m_buf].modifiable = false;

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
