local M = {}

local panel_prefixes = {
	"NormalFloat",
	"FloatBorder",
	"FloatTitle",
	"Telescope",
	"NeoTree",
	"NvimTree",
	"WhichKey",
	"BufferLine",
	"MiniNotify",
	"StatusLine",
	"Lualine",
	"lualine",
}

local always_clear = {
	"Normal",
	"NormalNC",
	"SignColumn",
	"EndOfBuffer",
	"FoldColumn",
	"LineNr",
	"CursorLineNr",
	"WinSeparator",
	"VertSplit",
	"TabLineFill",
	"MsgArea",
	"Folded",
}

local function is_panel(name)
	if name:sub(1, 9) == "lualine_a" then
		return false
	end
	for _, prefix in ipairs(panel_prefixes) do
		if name:sub(1, #prefix) == prefix then
			return true
		end
	end
	return false
end

local function clear_bg(name)
	local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
	if hl.bg == nil and hl.ctermbg == nil then
		return
	end
	hl.bg = nil
	hl.ctermbg = nil
	vim.api.nvim_set_hl(0, name, hl)
end

function M.apply()
	local ok, palette = pcall(require, "palette")
	local bg = ok and tonumber(palette.colors.bg:sub(2), 16) or nil

	for _, name in ipairs(always_clear) do
		clear_bg(name)
	end

	for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
		if is_panel(name) or (bg ~= nil and hl.bg == bg) then
			clear_bg(name)
		end
	end
end

function M.lualine(theme)
	if type(theme) ~= "table" then
		return theme
	end
	local out = vim.deepcopy(theme)
	for _, mode in pairs(out) do
		for _, section in pairs(mode) do
			if section.bg ~= nil and (section.gui == nil) then
				section.bg = "NONE"
			end
		end
	end
	return out
end

function M.setup()
	local group = vim.api.nvim_create_augroup("ConfigTransparent", { clear = true })
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = M.apply,
	})
	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = { "LazyDone", "VeryLazy" },
		callback = function()
			vim.schedule(M.apply)
		end,
	})
end

return M
