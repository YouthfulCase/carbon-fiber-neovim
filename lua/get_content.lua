local api   = vim.api;
local fn    = vim.fn;

local m_get_content = {};

function m_get_content.get_cursor_line()
    local cursor_pos = api.nvim_win_get_cursor(0);
    if not cursor_pos then return; end
    local lines = api.nvim_buf_get_lines(0, cursor_pos[1] - 1, cursor_pos[1], false);
    return lines[1], cursor_pos[1] - 1, cursor_pos[2];
end

function m_get_content.get_cursor_left_char()
    local line, _, col = m_get_content.get_cursor_line();
    if not line or col == 0 then return; end

    local char_index = fn.charidx(line, col - 1);
    return fn.strcharpart(line, char_index, 1);
end

function m_get_content.get_cursor_char()
    local line, _, col = m_get_content.get_cursor_line();
    if not line or col >= #line then return; end

    local char_index = fn.charidx(line, col);
    return fn.strcharpart(line, char_index, 1);
end

return m_get_content;
