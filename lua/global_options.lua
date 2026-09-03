local opt = vim.opt

local global_options = {};

function global_options.init()
	opt.number 			= true;
	opt.shiftwidth 		= 4;
	opt.tabstop 		= 4;
	opt.autoindent 		= true;
	opt.wrap 			= false;
	opt.expandtab		= false;
	opt.cursorline 		= true;
	opt.ignorecase 		= true;
	opt.smartcase 		= true;
	opt.termguicolors 	= true;
	opt.foldmethod		= "indent";

	opt.fillchars:append "eob: ";
	opt.mouse:append "a";
	opt.clipboard:append "unnamedplus";
end

return global_options;
