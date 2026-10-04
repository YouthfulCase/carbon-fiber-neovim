local keymap    = vim.keymap;
local wo        = vim.wo;

local global_keymaps = {};

function global_keymaps.init()
    keymap.set('n', "<c-s>",    ":w <cr> :mkview <cr>");
    keymap.set('n', "<c-q>",    ":q! <cr>");
    keymap.set('n', "sd",       "<c-w>v");
    keymap.set('n', "sw",       "<c-w>s");
    keymap.set('n', "<c-e>",    ":nohl <cr>");
    keymap.set('n', "<right>",  "l");
    keymap.set('n', "<left>",   "h");
    keymap.set('n', "<up>",     "k");
    keymap.set('n', "<down>",   "j");

	keymap.set('n', "<c-right>", 	"<c-w>l");
	keymap.set('n', "<c-left>", 	"<c-w>h");
	keymap.set('n', "<c-up>", 		"<c-w>k");
	keymap.set('n', "<c-down>", 	"<c-w>j");

    keymap.set('n', "<tab>",    function()
        wo.number = not wo.number;
        wo.relativenumber = not wo.relativenumber;
    end);
end

return global_keymaps;
