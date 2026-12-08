local keymap = vim.keymap;
local fn     = vim.fn;

local get_content = require "carbon-fiber-neovim.utilities.get_content";

local m_pairs = {
    ["\""]  = "\"\"",
    ["\'"]  = "\'\'",
    ["("]   = "()",
    ["["]   = "[]",
    ["{"]   = "{}",
    ["<"]   = "<>"
};

local function smart_delete()
    if fn.pumvisible() == 1 then return "<backspace>"; end

    local left_char = get_content.get_cursor_left_char();
    if left_char and m_pairs[left_char] then
        local right_char = get_content.get_cursor_char();
        local closing = m_pairs[left_char]:sub(2, 2);
        if right_char == closing then
            return "<right><backspace><backspace>";
        end
    end

    return "<backspace>";
end

local m_auto_pair = {}

function m_auto_pair.pairs() 
    return m_pairs;
end

function m_auto_pair.init()
    for i, v in pairs(m_pairs) do
        keymap.set('i', i, v .. "<left>", {noremap = true, silent = true});
    end

    keymap.set('i', "<backspace>", smart_delete, {noremap = true, silent = true, expr = true});
end

return m_auto_pair;
