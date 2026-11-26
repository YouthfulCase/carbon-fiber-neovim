local lsp 			= vim.lsp;
local api 			= vim.api;
local keymap		= vim.keymap;
local fn			= vim.fn;
local snippet		= vim.snippet;
local fs			= vim.fs;
local diagnostic	= vim.diagnostic;
local tbl_contains	= vim.tbl_contains;

local m_lsp = {};

m_lsp.trigger_chars = {
	'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm',
	'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
	'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
	'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
	'.', ':', '@'
};

m_lsp.lsp_autocmds = {
	{
		pattern = {"shaderslang", "slang"},
		callback = function(event)
			lsp.start({
				name = "slangd",
				cmd = {"slangd"},
				root_dir = fs.root(event.buf, {".git", "slangdconfig.json"}),
				settings = {
					slang = {
						inlayHints = {
							deducedTypes = true,
							parameterNames = true
						}
					}
				}
			});
		end
	},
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
	},
	{
		pattern = {"sh", "bash", "bashrc", "zsh"},
		callback = function(event)
			lsp.start({
				name = "bashls",
				cmd = {"bash-language-server", "start"},
				root_dir = fs.root(event.buf, {
					".git",
					".shellcheckrc",
					".editorconfig"
				}),
				settings = {
					bashIde = {
						-- an empty path disables the tool
						shellcheckPath = fn.executable "shellcheck" == 1 and "shellcheck" or "",
						shellcheckExternalSources = true,
						shfmt = {
							path = fn.executable "shfmt" == 1 and "shfmt" or "",
							languageDialect = "auto",
							-- let .editorconfig win when it has shfmt options
							ignoreEditorconfig = false
						}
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

function m_lsp.hover()
	lsp.buf.hover({ border = "single", silent = true });
end

function m_lsp.definition()
	lsp.buf.definition({ reuse_win = true });
end

function m_lsp.references()
	lsp.buf.references({ includeDeclaration = false });
end

function m_lsp.convert_completion(_item)
	local _kind = lsp.protocol.CompletionItemKind[_item.kind];

	return {
		abbr = _item.label;
		kind = "";
		menu = _kind and string.format("(%s)", _kind) or "";
	};
end

function m_lsp.on_enter()
	if fn.pumvisible() == 1 then return "<c-y>"; end
	if snippet.active() then return "<Cmd>lua vim.snippet.stop()<CR>"; end
	return "<cr>";
end

function m_lsp.completion()
	lsp.completion.get();
end

function m_lsp.start_lsp()
	for _, v in ipairs(m_lsp.lsp_autocmds) do
		api.nvim_create_autocmd("FileType", v);
	end
end

function m_lsp.lsp_attach(event)
	local opts = {buffer = event.buf, silent = true, noremap = true};
	keymap.set('n', "gr", m_lsp.references, opts);
	keymap.set('n', "gd", m_lsp.definition, opts);
	keymap.set('n', "K", m_lsp.hover, opts);
	keymap.set('i', "<c-space>", m_lsp.completion, {silent = true, noremap = true});

	local client = lsp.get_client_by_id(event.data.client_id);
	if not client then return; end

	if client:supports_method "textDocument/completion" then
		local provider = client.server_capabilities.completionProvider;
		if provider then
			local triggers = provider.triggerCharacters or {};
			for _, char in ipairs(m_lsp.trigger_chars) do
				if not tbl_contains(triggers, char) then
					table.insert(triggers, char);
				end
			end
			provider.triggerCharacters = triggers;
		end

		lsp.completion.enable(true, client.id, event.buf, {
			autotrigger = true,
			convert = m_lsp.convert_completion
		});
	end

	if client:supports_method "textDocument/formatting" then
		keymap.set('n', "<c-f>", function()
			lsp.buf.format({ async = true });
		end, opts);
	end
end

function m_lsp.init()
	m_lsp.start_lsp();
	m_lsp.init_diagnostic();
	keymap.set('n', "\\", m_lsp.switch_diagnostic, {silent = true, noremap = true});
	keymap.set('i', "<cr>", m_lsp.on_enter, {expr = true, silent = true});
	api.nvim_create_autocmd("LspAttach", {
		callback = m_lsp.lsp_attach
	});
end

return m_lsp;
