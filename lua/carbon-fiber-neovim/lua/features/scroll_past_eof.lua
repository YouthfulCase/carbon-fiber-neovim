local api = vim.api;
local bo  = vim.bo;

local scroll_past_eof = {};

scroll_past_eof.m_ns = api.nvim_create_namespace "scroll_past_eof";

local s_topline  = {};
local s_pending  = {};
local s_attached = {};

local function blank_virt_lines(_count)
	local _lines = {};
	for i = 1, _count do
		_lines[i] = { { "", "" } };
	end
	return _lines;
end

local function attach(_buf)
	if s_attached[_buf] then
		return;
	end
	s_attached[_buf] = true;

	api.nvim_buf_attach(_buf, false, {
		on_lines = function(_, _b)
			local _win = api.nvim_get_current_win();
			if api.nvim_win_get_buf(_win) == _b then
				s_topline[_b] = vim.fn.winsaveview().topline;
				s_pending[_b] = true;
			end
			return false;
		end
	});
end

function scroll_past_eof.update(_win)
	if not api.nvim_win_is_valid(_win) then
		return;
	end

	if api.nvim_win_get_config(_win).relative ~= "" then
		return;
	end

	local _buf = api.nvim_win_get_buf(_win);
	if not api.nvim_buf_is_loaded(_buf) or bo[_buf].buftype ~= "" then
		return;
	end

	attach(_buf);

	api.nvim_buf_clear_namespace(_buf, scroll_past_eof.m_ns, 0, -1);

	local _last = api.nvim_buf_line_count(_buf);
	local _pad	= api.nvim_win_get_height(_win);

	if _last < 1 or _pad < 1 then
		return;
	end

	api.nvim_buf_set_extmark(_buf, scroll_past_eof.m_ns, _last - 1, 0, {
		virt_lines = blank_virt_lines(_pad)
	});

	if s_pending[_buf] then
		s_pending[_buf] = false;
		local _pre = s_topline[_buf];
		if type(_pre) == "number" then
			local _cur = api.nvim_win_get_cursor(_win)[1];
			if _cur >= _last and _cur - _pre + 1 <= _pad then
				vim.fn.winrestview({ topline = _pre });
			end
		end
	end
end

function scroll_past_eof.init()
	api.nvim_create_autocmd(
		{ "BufWinEnter", "WinEnter", "TextChanged", "TextChangedI", "InsertLeave" },
		{
			callback = function()
				scroll_past_eof.update(api.nvim_get_current_win());
			end
		}
	);

	api.nvim_create_autocmd("WinResized", {
		callback = function()
			for _, _win in ipairs(api.nvim_tabpage_list_wins(0)) do
				scroll_past_eof.update(_win);
			end
		end
	});

	api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
		callback = function(_ev)
			s_attached[_ev.buf] = nil;
			s_topline[_ev.buf]  = nil;
			s_pending[_ev.buf]  = nil;
		end
	});
end

return scroll_past_eof;
