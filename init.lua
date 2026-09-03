local api       = vim.api;
local defer_fn  = vim.defer_fn;
local fn        = vim.fn;

local global_options    = require "global_options"
local global_styles     = require "global_styles"
local global_keymaps    = require "global_keymaps";
local file_types		= require "file_types";

global_options.init();
global_styles.set_style(global_styles.style());
global_styles.init();
global_keymaps.init();
file_types.init();

api.nvim_create_autocmd(
    "VimEnter",
    {
        once = true,
        callback = function()
            defer_fn(function()
                print(fn.nr2char(0xe6ae) .. " : all init succeed");
            end, 100)
        end
    }
);
