local api = vim.api;
local bo  = vim.bo;

local scroll_past_eof = {};

scroll_past_eof.m_ns = api.nvim_create_namespace "scroll_past_eof";

local function blank_virt_lines(_count)
	local _lines = {};
	for i = 1, _count do
		_lines[i] = { { "", "" } };
	end
	return _lines;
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

	api.nvim_buf_clear_namespace(_buf, scroll_past_eof.m_ns, 0, -1);

	local _last = api.nvim_buf_line_count(_buf);
	local _pad	= api.nvim_win_get_height(_win);

	if _last < 1 or _pad < 1 then
		return;
	end

	api.nvim_buf_set_extmark(_buf, scroll_past_eof.m_ns, _last - 1, 0, {
		virt_lines = blank_virt_lines(_pad)
	});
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
end

return scroll_past_eof;
