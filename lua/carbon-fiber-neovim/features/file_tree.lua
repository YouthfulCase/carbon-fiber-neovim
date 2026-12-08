local keymap    = vim.keymap;
local wo        = vim.wo;
local fn        = vim.fn;
local api       = vim.api;
local bo        = vim.bo;
local defer_fn  = vim.defer_fn;
local uv        = vim.uv;
local fs        = vim.fs;

local get_content   = require "carbon-fiber-neovim.utilities.get_content";
local stack         = require "carbon-fiber-neovim.utilities.stack";
local file_types	= require "carbon-fiber-neovim.globals.file_types";

local TREE_BUFFER_NAME  = "file_tree";
local TREE_WINDOW_WIDTH = 30;
local MAX_RECUR_SIZE    = 1024;

local m_cwd;

local m_files   = {};
local m_maps    = {};

local m_buffer;
local m_window;

local m_opened   = false;
local m_watches  = {};

local m_icon_ns = api.nvim_create_namespace("file_tree_icons");

local function parent_path(_path)
    local parent = fn.fnamemodify(_path, ":h");
    if parent == _path then return; end
    return parent;
end

local m_file_tree = {};

local function watch_path(_path)
	if m_watches[_path] then return; end

	local _watch = uv.new_fs_event();
	_watch:start(_path, {}, vim.schedule_wrap(function()
		m_file_tree.refresh();
	end));

	m_watches[_path] = _watch;
end

local function unwatch_path(_path)
	local _watch = m_watches[_path];
	if not _watch then return; end

	_watch:close();
	m_watches[_path] = nil;
end

local function on_join()
	local line, row = get_content.get_cursor_line();

	if row == 0 then
		local _parent = parent_path(m_cwd);
		if not _parent then return; end
		m_file_tree.set_cwd(_parent);
	end

    local _fs_obj = m_maps[row];
    if not _fs_obj then return; end

	m_file_tree.set_cwd(_fs_obj.m_path);
end

local function on_open()
    local line, row = get_content.get_cursor_line();
    local _fs_obj = m_maps[row];
    if not _fs_obj then return; end
    
    if _fs_obj.m_type == "directory" then
        _fs_obj.m_opened = not _fs_obj.m_opened;
        if _fs_obj.m_opened then
            watch_path(_fs_obj.m_path);
        else
            unwatch_path(_fs_obj.m_path);
        end
    else
		local _path = _fs_obj.m_path;
		local bufnr = fn.bufnr(_path);

		if
			bufnr == -1 or
			not api.nvim_buf_is_loaded(bufnr)
		then
			bufnr = fn.bufadd(_path);
		end

		local cur_win = api.nvim_get_current_win();
		local wins = {};
		for _, win in ipairs(api.nvim_list_wins()) do
			if win ~= cur_win and api.nvim_win_is_valid(win) then
				table.insert(wins, win);
			end
		end

		local win_counts = #wins;
		if win_counts == 0 then
			vim.cmd("vsplit " .. fn.fnameescape(_path));
			local new_win = api.nvim_get_current_win();
			vim.cmd("wincmd L");
			if api.nvim_win_is_valid(m_window) then
				api.nvim_win_set_width(m_window, TREE_WINDOW_WIDTH);
			end
			api.nvim_set_current_win(new_win);
		elseif win_counts == 1 then
			api.nvim_set_current_win(wins[1]);
			api.nvim_set_current_buf(bufnr);
		else
			local ans = fn.input("File_tree/Input window id : ");
			local win_id = tonumber(ans);

			if not win_id then print("File_Tree/Invalid input"); return; end
			win_id = win_id + 1000;
			if not api.nvim_win_is_valid(win_id) then print("File_Tree/Invalid window id"); return; end
			
			api.nvim_set_current_win(win_id);
			api.nvim_set_current_buf(bufnr);
		end
    end

    m_file_tree.refresh();
end

local function on_refresh()
	m_file_tree.refresh();
	print "File_Tree/Refreshed";
end

local function on_append()
	local line, row = get_content.get_cursor_line();
	if row == 0 then return; end

	local _fs_obj = m_maps[row];
	if not _fs_obj then return; end

	local _path = _fs_obj.m_path;
	local _type = _fs_obj.m_type;

	local name = fn.input("File_Tree/Input file name : ");
	if name == "" then return; end

	local is_dir = name:sub(-1) == "/";
	if is_dir then name = name:sub(1, -2); end
	if name == "" then return; end

	if _type == "directory" then
		_path = _path .. "/" .. name;
	else
		_path = parent_path(_path);
		if not _path then return; end
		_path = _path .. "/" .. name;
	end

	if is_dir then
		uv.fs_mkdir(_path, 493);
	else
		local ok, _ = pcall(function()
			local f = io.open(_path, "a+");
			if f then f:close(); end
		end);
		if not ok then print("File_Tree/Failed to create file"); return; end
	end

	m_file_tree.refresh();
end

local function remove_tree(_path)
	local ok, err = uv.fs_unlink(_path);
	if ok then return; end

	for name, typ in fs.dir(_path) do
		remove_tree(_path .. "/" .. name);
	end

	uv.fs_rmdir(_path);
end

local function on_delete()
	local line, row = get_content.get_cursor_line();
	if row == 0 then return; end

	local _fs_obj = m_maps[row];
	if not _fs_obj then return; end

	local sure = fn.input(
		string.format("File_tree/Sure to delete \"%s\" ? (y or n) : ", _fs_obj.m_name)
	);

	if sure ~= 'y' then return; end

	remove_tree(_fs_obj.m_path);

	m_file_tree.refresh();
end

local function on_rename()
	local line, row = get_content.get_cursor_line();
	if row == 0 then return; end

	local _fs_obj = m_maps[row];
	if not _fs_obj then return; end

	local name = fn.input("File_Tree/Input new name : ", _fs_obj.m_name);
	if name == "" then return; end

	local _path = parent_path(_fs_obj.m_path);
	if not _path then return; end

	uv.fs_rename(_fs_obj.m_path, _path .. "/" .. name);

	m_file_tree.refresh();
end

function m_file_tree.set_cwd(_path)
    m_cwd = _path;
    m_files = {};
    m_file_tree.update_fs_obj(_path);
    m_file_tree.update_dir_obj(_path);
	watch_path(m_cwd);
	m_file_tree.refresh();
end

function m_file_tree.cwd()
    return m_cwd;
end

function m_file_tree.update_fs_obj(_path)
    local stat = uv.fs_stat(_path) or uv.fs_lstat(_path);
    if not stat then return; end
    if m_files[_path] then return; end

    local fs_obj = {
        m_path = _path,
        m_name = fs.basename(_path),
        m_type = stat.type
    };

    m_files[_path] = fs_obj;
end

function m_file_tree.update_dir_obj(_path)
    local fs_obj = m_files[_path];
    if not fs_obj then return; end
    if fs_obj.m_type ~= "directory" then return; end

    fs_obj.m_children = {};

    local children = {};
    for name, type in fs.dir(_path) do
        local child_path = _path .. '/' .. name;
        m_file_tree.update_fs_obj(child_path);
        if m_files[child_path] then
            table.insert(
                children,
                {name, m_files[child_path].m_type}
            );
        end
    end

    table.sort(children, function(l, r)
        if (l[2] ~= r[2]) then return r[2] == "directory"; end
		return l[1] > r[1];
    end)

    for i, v in ipairs(children) do
        table.insert(fs_obj.m_children, _path .. '/' .. v[1]);
    end
end

local function resolve_icon(_fs_obj)
	if _fs_obj.m_type == "directory" then
		if _fs_obj.m_opened then
			return file_types.icons.folder_opened;
		else
			return file_types.icons.folder_closed;
		end
	end
	return file_types.icons[_fs_obj.m_name];
end

function m_file_tree.draw_output_obj(_output_obj)
    local res = "";
    local tabstop = bo[m_buffer].tabstop;
    for i = 1, _output_obj.m_depth do
        for j = 1, tabstop do res = res .. ' '; end
    end

	local _fs_obj = _output_obj.m_obj;
	local _icon = resolve_icon(_fs_obj);
	res = res .. string.format(
		"%s %s",
		file_types.icon_char(_icon),
		_fs_obj.m_name
	);

    return res;
end

function m_file_tree.refresh()
    if not m_buffer then return; end

    local lines = {};

    table.insert(lines, string.format("$%s", m_cwd));

	m_file_tree.update_dir_obj(m_cwd);
    local cwd_obj = m_files[m_cwd];
    local cwd_children = cwd_obj.m_children;

    local recur_stack = stack.new();
    local output_objs = {};
    m_maps = {};
    for _, v in ipairs(cwd_children) do
        m_file_tree.update_dir_obj(v);
        if m_files[v] then
            stack.push_back(recur_stack, {m_files[v], 0});
        end
    end

    while not stack.empty(recur_stack) do
        local _fs_obj, _depth = unpack(stack.back(recur_stack));
        stack.pop_back(recur_stack);

        if _fs_obj then
            table.insert(
                output_objs,
                {m_obj = _fs_obj, m_depth = _depth}
            );

            table.insert(m_maps, _fs_obj);

            if _fs_obj.m_opened then 
                for _, child_path in ipairs(_fs_obj.m_children or {}) do
                    m_file_tree.update_dir_obj(child_path);
                    if m_files[child_path] then
                        stack.push_back(recur_stack, {m_files[child_path], _depth + 1});
                    end
                end
            end
        end
    end

    for _, v in ipairs(output_objs) do
        table.insert(lines, m_file_tree.draw_output_obj(v));
    end

    bo[m_buffer].modifiable = true;
    api.nvim_buf_set_lines(m_buffer, 0, -1, false, lines);
    bo[m_buffer].modifiable = false;

    api.nvim_buf_clear_namespace(m_buffer, m_icon_ns, 0, -1);

    local tabstop = bo[m_buffer].tabstop;
    for i, v in ipairs(output_objs) do
        local _fs_obj = v.m_obj;
        local _icon = resolve_icon(_fs_obj);
        local _group = string.format(
			"FileTreeIcon_%s",
			file_types.icon_color(_icon):gsub("#", "")
		);
        local _col = v.m_depth * tabstop;
        local _char = file_types.icon_char(_icon);
        api.nvim_buf_set_extmark(m_buffer, m_icon_ns, i, _col, {
            hl_group = _group,
            end_col  = _col + #_char,
        });
    end
end

function m_file_tree.open()
    m_window = api.nvim_open_win(
        m_buffer,
        true,
        {
            split = "left",
            width = TREE_WINDOW_WIDTH,
        }
    );

    m_opened = true;
    wo[m_window].foldmethod = "manual";
    wo[m_window].numberwidth = 1;
    m_file_tree.refresh();
end

function m_file_tree.close()
    if m_window and api.nvim_win_is_valid(m_window) then
        api.nvim_win_close(m_window, true);
    end
    for _path, _watch in pairs(m_watches) do
        _watch:close();
    end
    m_watches = {};
    m_opened = false;
end

function m_file_tree.switch()
    m_opened = not m_opened;
    if m_opened then m_file_tree.open(); else m_file_tree.close(); end
end

function m_file_tree.init()
    m_file_tree.set_cwd(fn.getcwd());

    m_buffer = api.nvim_create_buf(false, true);
    api.nvim_buf_set_name(m_buffer, TREE_BUFFER_NAME);
    bo[m_buffer].buftype    = "nofile";
    bo[m_buffer].filetype   = TREE_BUFFER_NAME;
    bo[m_buffer].tabstop    = 2;
    bo[m_buffer].modifiable = false;

    keymap.set('n', "<enter>", on_open, {buffer = m_buffer, silent = true});
    keymap.set('n', "<2-LeftMouse>", on_open, {buffer = m_buffer, silent = true});
	keymap.set('n', "<c-r>", on_refresh, {buffer = m_buffer, silent = true});
	keymap.set('n', "j", on_join, {buffer = m_buffer, silent = true});
	keymap.set('n', "a", on_append, {buffer = m_buffer, silent = true});
	keymap.set('n', "d", on_delete, {buffer = m_buffer, silent = true});
	keymap.set('n', "r", on_rename, {buffer = m_buffer, silent = true});

    keymap.set('n', "<space>", m_file_tree.switch);
end

return m_file_tree;
