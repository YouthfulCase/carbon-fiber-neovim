local keymap    = vim.keymap;
local wo        = vim.wo;

local auto_pair = require "auto_pair";
local file_tree = require "file_tree";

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

    keymap.set('n', "<tab>",    function()
        wo.number = not wo.number;
        wo.relativenumber = not wo.relativenumber;
    end);

    auto_pair.init();

    file_tree.init();
end

return global_keymaps;
