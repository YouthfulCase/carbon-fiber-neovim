local api       = vim.api;
local defer_fn  = vim.defer_fn;
local fn        = vim.fn;

local err_handler = require "err_handler";

local global_options    = require "global_options"
local global_styles     = require "global_styles"
local global_keymaps    = require "global_keymaps";
local file_types		= require "file_types";

local auto_pair			= require "auto_pair";
local file_tree			= require "file_tree";
local status_line		= require "status_line";

err_handler.pcall(global_options.init);
err_handler.pcall(global_styles.init);
err_handler.pcall(global_keymaps.init);
err_handler.pcall(file_types.init);

err_handler.pcall(auto_pair.init);
err_handler.pcall(file_tree.init);
err_handler.pcall(status_line.init);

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
