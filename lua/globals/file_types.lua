local filetype 	= vim.filetype;
local fn		= vim.fn;

local function modify_filetype()
	filetype.add({
		extension = {
			h = "cpp"
		}
	});
end

local file_types = {};

file_types.icons = {
	default = {0xe64e, "#dddddd"},

	-- folders
	folder_closed = {0xe5ff, "#dcb67a"},
	folder_opened = {0xe5fe, "#dcb67a"},

	-- names
	[".gitignore"]	= {0xe65d, "#f0616f"},
	[".git"]	= {0xe65d, "#f0616f"},
	["README"]		= {0xf15c, "#56b6c2"},
	["README.txt"]	= {0xf15c, "#56b6c2"},
	["readme"]		= {0xf15c, "#56b6c2"},
	["readme.txt"]	= {0xf15c, "#56b6c2"},
	["LICENSE"]		= {0xf24e, "#e3b341"},
	["LICENSE.txt"]	= {0xf24e, "#e3b341"},
	["LICENCE"]		= {0xf24e, "#e3b341"},
	["LICENCE.txt"]	= {0xf24e, "#e3b341"},
	["COPYING"]		= {0xf24e, "#e3b341"},
	[".vimrc"]	= {0xe62b, "#9db875"},
	[".gvimrc"]	= {0xe62b, "#9db875"},
	vimrc		= {0xe62b, "#9db875"},
	Makefile	= {0xe673, "#e37933"},

	-- shell
	[".bashrc"]			= {0xe795, "#89e051"},
	[".bash_profile"]	= {0xe795, "#89e051"},
	[".bash_aliases"]	= {0xe795, "#89e051"},
	[".bash_logout"]	= {0xe795, "#89e051"},
	[".zshrc"]			= {0xe795, "#89e051"},
	[".zprofile"]		= {0xe795, "#89e051"},
	[".zshenv"]			= {0xe795, "#89e051"},
	[".zlogin"]			= {0xe795, "#89e051"},
	[".zlogout"]		= {0xe795, "#89e051"},
	[".profile"]		= {0xe795, "#89e051"},

	-- exts
	sh		= {0xe795, "#89e051"},
	bash	= {0xe795, "#89e051"},
	zsh		= {0xe795, "#89e051"},
	cpp 	= {0xe61d, "#519aba"},
	c		= {0xe61e, "#519aba"},
	h 		= {0xe646, "#519aba"},
	hpp 	= {0xe646, "#519aba"},
	hh 		= {0xe646, "#519aba"},
	hxx 	= {0xe646, "#519aba"},
	["h++"]	= {0xe646, "#519aba"},
	slang	= {0xf0e7, "#c586c0"},
	sl 		= {0xf0e7, "#c586c0"},
	md 		= {0xf15c, "#56b6c2"},
	lua		= {0xe620, "#51a0cf"},
	asm		= {0xe637, "#ff2b2b"},
	rust	= {0xe68b, "#dea584"},
	vimrc	= {0xe62b, "#9db875"},
	py 		= {0xe606, "#3776ab"},
	pyw 	= {0xe606, "#3776ab"},
	js 		= {0xf2ee, "#f7df1e"},
	mjs 	= {0xf2ee, "#f7df1e"},
	cjs 	= {0xf2ee, "#f7df1e"},
	jsx 	= {0xf2ee, "#f7df1e"},
	qjs 	= {0xf2ee, "#f7df1e"},
	png 	= {0xe60d, "#f07178"},
	jpg 	= {0xe60d, "#f07178"},
	jpeg 	= {0xe60d, "#f07178"},
	gif 	= {0xe60d, "#f07178"},
	svg 	= {0xe60d, "#f07178"},
	webp 	= {0xe60d, "#f07178"},
	bmp 	= {0xe60d, "#f07178"},
	ico 	= {0xe60d, "#f07178"},
	tif 	= {0xe60d, "#f07178"},
	tiff 	= {0xe60d, "#f07178"}

};
local icon_mt = {
	__index = function(_t, _k)
		local ext = fn.fnamemodify(_k, ":e");

		if rawget(_t, _k) then
			return rawget(_t, _k);
		elseif rawget(_t, ext) then
			return rawget(_t, ext);
		else
			return rawget(_t, "default");
		end
	end
}
setmetatable(file_types.icons, icon_mt);

local function icon_char(_icon)
	return fn.nr2char(_icon[1]);
end

local function icon_color(_icon)
	return _icon[2];
end

file_types.icon_char  = icon_char;
file_types.icon_color = icon_color;

function file_types.init()
	modify_filetype();
end

return file_types;