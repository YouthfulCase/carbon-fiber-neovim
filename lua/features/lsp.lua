local lsp 			= vim.lsp;
local split			= vim.split;
local bo			= vim.bo;
local api 			= vim.api;
local keymap		= vim.keymap;
local fs			= vim.fs;
local diagnostic	= vim.diagnostic;
local tbl_get		= vim.tbl_get;
local tbl_contains	= vim.tbl_contains;
local tbl_isempty	= vim.tbl_isempty;
local uri_to_fname	= vim.uri_to_fname;
local v				= vim.v;
local schedule		= vim.schedule;
local cmd			= vim.cmd;

local notice_window 	= require "utilities/notice_window";
local selection_window	= require "utilities/selection_window";
local get_content		= require "utilities/get_content";

local m_lsp = {};

m_lsp.m_trigger_chars = {
	'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm',
	'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
	'.', ':', '@', "::", "->"
};

m_lsp.m_insert_chars = {
	';', '\'', '\"', '>',
	'(', ')', '[', ']', '{', '}'
};

m_lsp.m_no_del_chars = {
	'.', ',', ';', ':', '='
};

m_lsp.lsp_autocmds = {
	{
		pattern = "lua",
		callback = function(event)
			lsp.start({
				name = "lua-language-server",
				cmd = {"lua-language-server"},
				root_dir = fs.root(event.buf, {".git", ".luarc.json", ".luarc.jsonc"}),
				settings = {
					Lua = {
						telemetry = {enable = false},
						workspace = {checkThirdParty = false}
					}
				}
			});
		end
	},
	{
		pattern = {"c", "cpp", "objc", "objcpp", "cuda", "proto"},
		callback = function(event)
			lsp.start({
				name = "clangd",
				cmd = {"clangd"},
				root_dir = fs.root(event.buf, {
					".clangd",
					".clang-tidy",
					".clang-format",
					"compile_commands.json",
					"compile_flags.txt",
					"Makefile",
					"CMakeLists.txt",
					".git"
				}),
				capabilities = {
					offsetEncoding = {"utf-16", "utf-8"},
				},
			});
		end
	}
};

function m_lsp.init_diagnostic()
	diagnostic.config({
		virtual_text 		= true,
		signs 				= true,
		underline			= true,
		severity_sort		= false,
		update_in_insert	= false
	});
end

m_lsp.diagnostic = true;
function m_lsp.switch_diagnostic()
	m_lsp.diagnostic = not m_lsp.diagnostic;

	diagnostic.config({
		virtual_text 	= m_lsp.diagnostic,
		signs			= m_lsp.diagnostic,
		underline		= m_lsp.diagnostic
	})
end

m_lsp.m_hover_buf = api.nvim_create_buf(false, true);
function m_lsp.show_hover(err, result, ctx, config)
	if not (result and result.contents) then return; end

	local _contents = result.contents;
	local _content_text = "";
	local _content_type = type(_contents);

	if _content_type == "string" then
		_content_text = _contents;
	elseif _content_type == "table" then
		_content_text = _contents.value;
	end

	if not _content_text then return; end

	local _buf	= m_lsp.m_hover_buf;
	local _lines = split(_content_text, '\n');

	bo[_buf].modifiable = true;
	api.nvim_buf_set_lines(_buf, 0, -1, false, _lines);
	bo[_buf].modifiable = false;

	notice_window.show(_buf);
end

function m_lsp.hover()
	local client = lsp.get_clients({bufnr = 0})[1];
	if not client then return; end

	local params = lsp.util.make_position_params(0, client.offset_encoding);
	lsp.buf_request(0, "textDocument/hover", params, m_lsp.show_hover);
end

m_lsp.m_references_buf = api.nvim_create_buf(false, true);
function m_lsp.show_references(err, result, ctx, config)
	if not result or tbl_isempty(result) then return; end

	local _lines = {};
	for _, loc in ipairs(result) do
		local _file = uri_to_fname(loc.uri);
		local _pos 	= loc.range.start;
		table.insert(_lines, string.format("%s:%d:%d", _file, _pos.line + 1, _pos.character + 1));
	end

	local _buf = m_lsp.m_references_buf;

	bo[_buf].modifiable = true;
	api.nvim_buf_set_lines(_buf, 0, -1, false, _lines);
	bo[_buf].modifiable = false;

	notice_window.show(_buf);
end

function m_lsp.references()
	local client = lsp.get_clients({bufnr = 0})[1];
	if not client then return; end

	local params = lsp.util.make_position_params(0, client.offset_encoding);
	params.context = {includeDeclaration = false};
	lsp.buf_request(0, "textDocument/references", params, m_lsp.show_references);
end

function m_lsp.selections_demapping()
	if not selection_window.m_cur_window then return; end
	selection_window.hide();
	keymap.del('i', "<down>");
	keymap.del('i', "<up>");
	keymap.del('i', "<cr>");
	keymap.del('i', "<c-x>");
	keymap.del('i', "<right>");
	keymap.del('i', "<left>");
end

function m_lsp.selections_mapping()
	keymap.set('i', "<down>", function()
		selection_window.select(selection_window.m_cur_selecting + 1);
	end, {silent = true});

	keymap.set('i', "<up>", function()
		selection_window.select(selection_window.m_cur_selecting - 1);
	end, {silent = true});

	keymap.set('i', "<c-x>", m_lsp.selections_demapping, {silent = true});
	keymap.set('i', "<left>", m_lsp.selections_demapping, {silent = true});
	keymap.set('i', "<right>", m_lsp.selections_demapping, {silent = true});

	keymap.set('i', "<cr>", function()
		selection_window.on_callback();
		m_lsp.selections_demapping();
	end, {silent = true});
end

function m_lsp.show_completion(err, result, ctx, config)
	if not result then
		selection_window.hide();
		return;
	end

	local _items = result.items or result;
	local _lines = {};
	local _kinds = lsp.protocol.CompletionItemKind;

	for _, item in ipairs(_items) do
		local _kind = _kinds[item.kind] or "";
		local _label = item.label or item.insertText or "";
		if _kind ~= "" then
			_kind = string.format("(%s)", _kind);

			local _width = selection_window.m_opts.width;
			local _space_len = _width - #_kind - #_label - 5;
			local _space = "";
			for _ = 1, _space_len do _space = _space .. " "; end
			table.insert(_lines, string.format("%s%s%s", _label, _space, _kind));
		else
			table.insert(_lines, _label);
		end
	end

	if tbl_isempty(_lines) then return; end

	selection_window.show(_lines, function(_selections, _i)
		local _item = _items[_i];
		if _item then
			m_lsp.accept_completion(_item);
		end
	end);

	m_lsp.selections_mapping();
end

function m_lsp.accept_completion(_item)
	local _text_edit = _item.textEdit;
	local _new_text;
	if _text_edit and _text_edit.newText then
		_new_text = _text_edit.newText;
	else
		_new_text = _item.insertText or _item.label or "";
	end

	if not tbl_contains(m_lsp.m_no_del_chars, get_content.get_cursor_left_char()) then
		cmd "normal! b";
		cmd "normal! dw";
	end
	if not tbl_contains(m_lsp.m_insert_chars, get_content.get_cursor_char()) then
		cmd "startinsert!";
	else
		cmd "startinsert";
	end
	api.nvim_input(_new_text);
end

function m_lsp.completion()
	local client = lsp.get_clients({bufnr = 0})[1];
	if not client then return; end

	local params = lsp.util.make_position_params(0, client.offset_encoding);
	params.context = {triggerKind = 1};
	lsp.buf_request(0, "textDocument/completion", params, m_lsp.show_completion);
end

function m_lsp.start_lsp()
	for _, v in ipairs(m_lsp.lsp_autocmds) do
		api.nvim_create_autocmd("FileType", v);
	end
end

function m_lsp.lsp_attach(event)
	local opts = {buffer = event.buf, silent = true, noremap = true};
	keymap.set('n', "gr", m_lsp.references, opts);
	keymap.set('n', "gd", lsp.buf.definition, opts);
	keymap.set('n', "K", m_lsp.hover, opts);
	keymap.set('i', "<c-space>", m_lsp.completion, {silent = true, noremap = true});
	keymap.set('i', "<c-@>", m_lsp.completion, {silent = true, noremap = true});

	local client = lsp.get_client_by_id(event.data.client_id);
	if not client or not client:supports_method "textDocument/completion" then return; end
	local provider = client.server_capabilities.completionProvider;
	if provider then
		local triggers = tbl_get(provider, "triggerCharacters") or {};
		for _, char in ipairs(m_lsp.m_trigger_chars) do
			if not tbl_contains(triggers, char) then
				table.insert(triggers, char);
			end
		end
		provider.triggerCharacters = triggers;
	end

	api.nvim_create_autocmd("InsertCharPre", {
		buffer = event.buf,
		callback = function()
			if tbl_contains(m_lsp.m_trigger_chars, v.char) then
				schedule(m_lsp.completion);
			else
				schedule(m_lsp.selections_demapping);
			end
		end
	});
end

function m_lsp.init()
	m_lsp.start_lsp();
	m_lsp.init_diagnostic();
	api.nvim_create_autocmd("InsertLeave", {callback = m_lsp.selections_demapping});
	keymap.set('n', "\\", m_lsp.switch_diagnostic, {silent = true, noremap = true});
	api.nvim_create_autocmd("LspAttach", {
		callback = m_lsp.lsp_attach
	});
end

return m_lsp;
