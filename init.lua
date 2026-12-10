local fs 	 = vim.fs;
local api 	 = vim.api;
local fn 	 = vim.fn;
local wo	 = vim.wo;
local uv	 = vim.uv;
local keymap = vim.keymap;
local fn 	 = vim.fn;
local opt	 = vim.opt;

local config_dir = fs.joinpath(fn.stdpath("config"), "lua");

local function collect_configs()
	local configs = {};

	local carbon_obj;
	for name in fs.dir(config_dir) do

		local root = fs.joinpath(config_dir, name);
		local init_file = fs.joinpath(root, "init.lua");
		local stat = uv.fs_stat(init_file);
		if stat and stat.type == "file" then
			local obj = { name = name, root = root, path = init_file };
			if name == "carbon-fiber-neovim" then
				carbon_obj = obj;
			else
				table.insert(configs, obj);
			end
		end
	end

	table.sort(configs, function(a, b)
		return a.name < b.name
	end);
	table.insert(configs, 1, carbon_obj);

	return configs;
end

local function pick(items, on_choice)
	local win = api.nvim_list_wins()[1] or api.nvim_get_current_win();
	local prev_buf = api.nvim_win_get_buf(win);

	local lines = {};
	for i, item in ipairs(items) do
		lines[i] = ("  %d. %s"):format(i, item.name);
	end

	local buf = api.nvim_create_buf(false, true);
	api.nvim_buf_set_lines(buf, 0, -1, false, lines);

	api.nvim_win_set_buf(win, buf);
	api.nvim_set_current_win(win);
	api.nvim_win_set_cursor(win, { 1, 0 });

	local prev_cursorline = wo[win].cursorline;
	local prev_winhighlight = wo[win].winhighlight;

	wo[win].cursorline = true;
	wo[win].winhighlight = "Normal:Normal,CursorLine:PmenuSel";

	local function close()
		if api.nvim_win_is_valid(win) then
			api.nvim_win_set_buf(win, prev_buf);
			wo[win].cursorline = prev_cursorline;
			wo[win].winhighlight = prev_winhighlight;
		end
		if api.nvim_buf_is_valid(buf) then
			api.nvim_buf_delete(buf, { force = true });
		end
	end

	local function move(step)
		local row = api.nvim_win_get_cursor(win)[1];
		local target = math.max(1, math.min(#lines, row + step));
		api.nvim_win_set_cursor(win, { target, 0 });
	end

	local function choose(index)
		index = index or api.nvim_win_get_cursor(win)[1];
		local choice = items[index];
		if not choice then
			return;
		end
		close();
		on_choice(choice);
	end

	local function map(lhs, rhs)
		keymap.set("n", lhs, rhs, { buffer = buf, nowait = true, silent = true });
	end

	map("<CR>", function() choose() end);
	map("<2-LeftMouse>", function() choose() end);
	map("j", function() move(1) end);
	map("<Down>", function() move(1) end);
	map("k", function() move(-1) end);
	map("<Up>", function() move(-1) end);
	for i = 1, math.min(#items, 9) do
		map(tostring(i), function() choose(i) end);
	end
	map("<Esc>", close);
	map("<C-q>", close);
end

local function activate(config)
	local root = config.root;

	local orig_stdpath = fn.stdpath;
	fn.stdpath = function(what)
		if what == "config" then
			return root;
		end
		return orig_stdpath(what);
	end

	opt.runtimepath:prepend(root);
	opt.runtimepath:append(fs.joinpath(root, "after"));

	dofile(config.path);
end

local configs = collect_configs();

pick(configs, activate);
