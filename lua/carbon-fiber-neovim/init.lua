local api       = vim.api;
local defer_fn  = vim.defer_fn;
local fn        = vim.fn;

local no_error = true;

local err_handler 		= require "carbon-fiber-neovim.utilities.err_handler";

local function init()
	local scc, notice_window 	= err_handler.pcall("notice_window/", 	function() return require "carbon-fiber-neovim.utilities.notice_window"; end);

	local scc, global_options	= err_handler.pcall("global_options/", 	function() return require "carbon-fiber-neovim.globals.global_options"; end);
	local scc, global_styles    = err_handler.pcall("global_styles/", 	function() return require "carbon-fiber-neovim.globals.global_styles"; end);
	local scc, global_keymaps	= err_handler.pcall("global_keymaps/", 	function() return require "carbon-fiber-neovim.globals.global_keymaps"; end);
	local scc, file_types		= err_handler.pcall("file_types/", 		function() return require "carbon-fiber-neovim.globals.file_types"; end);

	local scc, auto_pair		= err_handler.pcall("auto_pair/", 		function() return require "carbon-fiber-neovim.features.auto_pair"; end);
	local scc, file_tree		= err_handler.pcall("file_tree/", 		function() return require "carbon-fiber-neovim.features.file_tree"; end);
	local scc, status_line		= err_handler.pcall("status_line/", 	function() return require "carbon-fiber-neovim.features.status_line"; end);
	local scc, help				= err_handler.pcall("help/", 			function() return require "carbon-fiber-neovim.features.help"; end);
	local scc, macros_checker	= err_handler.pcall("macros_checker/", 	function() return require "carbon-fiber-neovim.features.macros_checker"; end);
	local scc, scratch			= err_handler.pcall("scratch/", 		function() return require "carbon-fiber-neovim.features.scratch"; end);
	local scc, lsp				= err_handler.pcall("lsp/",				function() return require "carbon-fiber-neovim.features.lsp"; end);
	local scc, scroll_past_eof	= err_handler.pcall("scroll_past_eof/",	function() return require "carbon-fiber-neovim.features.scroll_past_eof"; end);

	no_error = no_error and select(1, err_handler.pcall("notice_window/", 	notice_window.init));
	no_error = no_error and select(1, err_handler.pcall("err_handler/", 	err_handler.init));

	no_error = no_error and select(1, err_handler.pcall("global_options/", 	global_options.init));
	no_error = no_error and select(1, err_handler.pcall("global_styles/", 	global_styles.init));
	no_error = no_error and select(1, err_handler.pcall("global_keymaps/", 	global_keymaps.init));
	no_error = no_error and select(1, err_handler.pcall("file_types/", 		file_types.init));

	no_error = no_error and select(1, err_handler.pcall("auto_pair/", 		auto_pair.init));
	no_error = no_error and select(1, err_handler.pcall("file_tree/", 		file_tree.init));
	no_error = no_error and select(1, err_handler.pcall("status_line/", 	status_line.init));
	no_error = no_error and select(1, err_handler.pcall("help/", 			help.init));
	no_error = no_error and select(1, err_handler.pcall("macros_checker/", 	macros_checker.init));
	no_error = no_error and select(1, err_handler.pcall("scratch/", 		scratch.init));
	no_error = no_error and select(1, err_handler.pcall("lsp/",				lsp.init));
	no_error = no_error and select(1, err_handler.pcall("scroll_past_eof/",	scroll_past_eof.init));

	if no_error then
		err_handler.push_msg(fn.nr2char(0xe6ae) .. " : all init succeed");
		defer_fn(function()
			api.nvim_set_current_win(notice_window.m_cur_window);
		end, 100);
	else 
		defer_fn(function()
			print "some errors occured";
		end, 100);
	end
end

return init;
