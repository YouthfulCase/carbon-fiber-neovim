local api = vim.api;

local file_types = require "globals.file_types";

local m_global_styles = {};
local m_cur_style = "blue";

m_global_styles.blue = {
	notice_window = {
		fg		= "#88ccee",
		bg		= "#112222",
		blend	= 10
	},

	notice_window_border = {
		fg		= "#88ccee",
		bg		= "#112222",
		blend	= 10
	},

	NormalFloat = {
		fg		= "#88ccee",
		bg		= "#112222"
	},

	FloatBorder = {
		fg		= "#88ccee",
		bg		= "#112222"
	},

	Pmenu = {
		fg		= "#88ccee",
		bg		= "#112222"
	},

	PmenuSel = {
		fg		= "#eeeeee",
		bg		= "#228866",
		bold	= true
	},

	PmenuExtra = {
		fg		= "#888888"
	},

	PmenuExtraSel = {
		fg		= "#eeeeee"
	},

	PmenuMatch = {
		fg		= "#ffaaff",
		bold	= true
	},

	PmenuMatchSel = {
		fg		= "#ffaaff",
		bold	= true
	},

	PmenuBorder = {
		fg		= "#88ccee",
		bg		= "#112222"
	},

	PmenuSbar = {
		bg		= "#112222"
	},

	PmenuThumb = {
		bg		= "#226677"
	},

	PreInsert = {
		fg		= "#777777"
	},

	Normal = {
		fg 		= "#dddddd",
		bg 		= "none",
		ctermbg	= "none"
	},

	cppModifier = {
		fg 		= "#ffffff",
		bg 		= "none",
		ctermbg	= "none",
		bold	= true
	},

	cppStatement = {
		fg 		= "#ffffff",
		bg 		= "none",
		ctermbg	= "none",
		bold	= true
	},

	cppAccess = {
		fg 		= "#ffffff",
		bg 		= "none",
		ctermbg	= "none",
		bold	= true
	},

	NonText = {
		bg		= "none",
		ctermbg	= "none"
	},

	String = {
		fg		= "#22bb80",
		bg		= "none",
		ctermbg	= "none"
	},

	Comment = {
		fg			= "#9988bb",
		underline	= true;
	},

	Keyword = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cPreCondit = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cDefine = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cInclude = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cStructure = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cBlock = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cRepeat = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cStatement = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cTypedef = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cConditional = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cppStructure = {
		fg		= "#66ffdd",
		italic	= true;
	},

	cTypeQualifier = {
		fg		= "#66ffdd",
		italic	= true;
	},

	shaderslangLayoutQual = {
		fg		= "#66ffdd",
		italic	= true;
	},

	shaderslangStorageClass = {
		fg		= "#66ffdd",
		italic	= true;
	},

	Function = {
		fg = "#66ddff"
	},

	cType = {
		fg = "#66ddff"
	},

	cParen = {
		fg = "#66ddff"
	},

	cppType = {
		fg = "#66ddff"
	},

	["@lsp.type.type.cpp"] = {
		fg 		= "#66ddff",
		bold	= true
	},

	["@lsp.type.typeParameter.cpp"] = {
		fg 		= "#ccddff",
		bold	= true,
		italic	= false
	},

	["@lsp.type.macro.cpp"] = {
		fg 		= "#ccddff",
		bold	= true,
		italic	= false
	},

	["@lsp.type.macro.c"] = {
		fg 		= "#ccddff",
		bold	= true,
		italic	= false
	},

	["@lsp.type.class.cpp"] = {
		fg 		= "#66ddff",
		bold	= true
	},

	["@lsp.type.class.c"] = {
		fg 		= "#66ddff",
		bold	= true
	},

	["@lsp.type.type.c"] = {
		fg 		= "#66ddff",
		bold	= true
	},

	["@lsp.type.type.shaderslang"] = {
		fg 		= "#66ddff",
		bold	= true
	},

	shaderslangType = {
		fg 		= "#66ddff",
		bold	= true
	},

	["@lsp.type.namespace.cpp"] = {
		fg = "#66ddff"
	},

	StatusLine = {
		fg		= "#dddddd",
		bg		= "#226677"
	},

	mode_normal = {
		fg		= "#eeeeee",
		bg		= "#2255aa",
		bold	= true
	},

	mode_insert = {
		fg		= "#eeeeee",
		bg		= "#228866",
		bold	= true
	},

	mode_visual = {
		fg		= "#eeeeee",
		bg		= "#443377",
		bold	= true
	},

	mode_command = {
		fg		= "#eeeeee",
		bg		= "#887722",
		bold	= true
	},

	mode_unknown = {
		fg		= "#eeeeee",
		bg		= "#222222",
		bold	= true
	},

	Cursorline = {
		underline = true
	},

	CursorlineNr = {
		fg			= "#ffaaff",
		italic		= true,
		underline	= true
	},

	LineNr = {
		fg		= "#aaaaaa",
		bold	= true
	},

	LineNrAbove = {
		fg		= "#aaaaaa",
		bold	= true
	},

	LineNrBelow = {
		fg		= "#aaaaaa",
		bold	= true
	},

    ErrorMsg = {
        fg      = "#ffffff",
        bg      = "#881111",
    },

    Search = {
        fg          = "#ffffff",
        bg          = "#666611",
        underline   = true
    },

    Folded = {
        fg          = "#ffaaff",
        bg          = "#223344",
        underline   = true,
        bold        = true
    }
};

local m_global_style = {};

function m_global_style.set_style(name)
	for i, v in pairs(m_global_styles[name]) do
		api.nvim_set_hl(0, i, v);
	end
	m_cur_style = name;
end

function m_global_style.style()
	return m_cur_style;
end

function m_global_style.style_data(name)
	return m_global_styles[name];
end

function m_global_style.init_icons()
	for _key, _icon in pairs(file_types.icons) do
		local _group = string.format("FileTreeIcon_%s", _icon[2]:gsub("#", ""));
		api.nvim_set_hl(0, _group, {fg = _icon[2]});
	end
end

function m_global_style.init()
	m_global_style.set_style(m_global_style.style());
	m_global_style.init_icons();
end

return m_global_style;
