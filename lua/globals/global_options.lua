local opt 	= vim.opt;
local g		= vim.g;

local global_options = {};

function global_options.init()
	g.neovide_opacity 			= 0.8;
	g.neovide_scale_factor 		= 0.7;
	g.neovide_padding_top		= 5;
	g.neovide_padding_bottom	= 5;
	g.neovide_padding_left		= 5;
	g.neovide_padding_right		= 5;

	opt.relativenumber 	= true;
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
	opt.linespace		= 1;
	opt.guifont			= "0xProto Nerd Font Propo:h16:w-0.75";

	opt.fillchars:append "eob: ";
	opt.mouse:append "a";
	opt.clipboard:append "unnamedplus";

	opt.completeopt		= {
		"menuone",
		"popup",
		"preinsert"
	};
	opt.completeitemalign	= "abbr,kind,menu";
	opt.complete		= ".^5,w^5,b^5,u^5,o";
	opt.autocompletedelay	= 60;
	opt.pumborder		= "single";
	opt.pumheight		= 10;
	opt.pummaxwidth		= 55;
end

return global_options;
