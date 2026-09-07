local lsp 			= vim.lsp;
local api 			= vim.api;
local keymap		= vim.keymap;
local fs			= vim.fs;
local diagnostic	= vim.diagnostic;
local tbl_get		= vim.tbl_get;
local tbl_contains	= vim.tbl_contains;

local m_lsp = {};

m_lsp.m_trigger_chars = {
	'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm',
	'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
	'.', ',', ':', '@', '(', '[', '{', '<', "::", "->"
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

function m_lsp.start_lsp()
	for _, v in ipairs(m_lsp.lsp_autocmds) do
		api.nvim_create_autocmd("FileType", v);
	end
end

function m_lsp.lsp_attach(event)
	local opts = {buffer = event.buf, silent = true, noremap = true};
	keymap.set('n', "gr", lsp.buf.references, opts);
	keymap.set('n', "gd", lsp.buf.definition, opts);
	keymap.set('n', "K", lsp.buf.hover, opts);

	local client = lsp.get_client_by_id(event.data.client_id);
	if client and client:supports_method "textDocument/completion" then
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

		lsp.completion.enable(
			true,
			client.id,
			event.buf,
			{autotrigger = true}
		);
	end
end

function m_lsp.init()
	m_lsp.start_lsp();
	m_lsp.init_diagnostic();
	keymap.set('n', "\\", m_lsp.switch_diagnostic, {silent = true, noremap = true});
	api.nvim_create_autocmd("LspAttach", {
		callback = m_lsp.lsp_attach
	});
end

return m_lsp;
