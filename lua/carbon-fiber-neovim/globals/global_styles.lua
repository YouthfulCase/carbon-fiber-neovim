local api = vim.api;

local file_types = require "carbon-fiber-neovim.globals.file_types";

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

	NonText = {
		bg		= "none",
		ctermbg	= "none"
	},

	String = {
		fg		= "#22bb66",
		bg		= "none",
		ctermbg	= "none"
	},
	
	Comment = {
		fg			= "#dd88dd",
		underline	= true;
	},

	Keyword = {
		fg		= "#66ffdd",
		italic	= true;
	},

	Function = {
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
