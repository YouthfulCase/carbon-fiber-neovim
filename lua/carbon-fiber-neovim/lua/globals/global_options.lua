local opt 	= vim.opt;
local g		= vim.g;
local api	= vim.api;
local wo	= vim.wo;

local global_options = {};

function global_options.init()
	g.neovide_opacity 			= 0.8;
	g.neovide_scale_factor 		= 0.65;
	g.neovide_padding_top		= 5;
	g.neovide_padding_bottom	= 5;
	g.neovide_padding_left		= 5;
	g.neovide_padding_right		= 5;

	opt.relativenumber 	= true;
	opt.number			= true;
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
		"nosort",
		"noinsert",
		"popup"
	};
	opt.completeitemalign	= "abbr,kind,menu";
	opt.complete			= ".^5,w^5,b^5,u^5,o";
	opt.autocompletedelay	= 0;
	opt.pumborder			= "single";
	opt.pumheight			= 10;
	opt.pummaxwidth			= 55;

	api.nvim_create_autocmd("WinNew", {
		callback = function()
			local _win = api.nvim_get_current_win();
			if api.nvim_win_get_config(_win).relative ~= "" then
				wo[_win].cursorline = false;
			end
		end
	});
end

return global_options;
