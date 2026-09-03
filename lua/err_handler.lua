local err_handler = {};

function err_handler.pcall(_func, ...)
	local scc, res = pcall(_func, ...);
	if scc then return res; end
end

return err_handler;
