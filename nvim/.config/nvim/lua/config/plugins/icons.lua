local function pascal(word)
	return (word:gsub("^%l", string.upper))
end

local function load_icons()
	local root = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")
	local path = root .. "/icons/icons.json"
	local ok, data = pcall(function()
		return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
	end)
	if not ok then
		vim.notify("icons.json not loaded: " .. tostring(data), vim.log.levels.WARN)
		return { colors = {}, files = {}, extensions = {}, directories = {} }
	end
	return data
end

local function to_spec(entries)
	local spec = {}
	for name, icon in pairs(entries) do
		spec[name] = { glyph = icon.glyph, hl = "MiniIcons" .. pascal(icon.color) }
	end
	return spec
end

local function apply_colors(colors)
	if vim.g.colors_name ~= "palette" then
		return
	end
	local palette = require("palette").colors
	for name, key in pairs(colors) do
		vim.api.nvim_set_hl(0, "MiniIcons" .. pascal(name), { fg = palette[key] })
	end
end

return {
	{ url = "https://github.com/echasnovski/mini.icons", config = function()
		local data = load_icons()
		local icons = require("mini.icons")
		icons.setup({
			style = "glyph",
			file = to_spec(data.files),
			extension = to_spec(data.extensions),
			directory = to_spec(data.directories or {}),
		})

		apply_colors(data.colors)
		vim.api.nvim_create_autocmd("ColorScheme", {
			group = vim.api.nvim_create_augroup("IconsPalette", { clear = true }),
			callback = function()
				apply_colors(data.colors)
			end,
		})

		icons.tweak_lsp_kind("replace", {
			Array = { hl = "MiniIconsOrange" },
		 Boolean = { hl = "MiniIconsOrange" },
			Class = { hl = "MiniIconsYellow" },
			Color = { hl = "MiniIconsGreen" },
			Constant = { hl = "MiniIconsOrange" },
			Constructor = { hl = "MiniIconsBlue" },
			Enum = { hl = "MiniIconsYellow" },
			EnumMember = { hl = "MiniIconsGreen" },
			Event = { hl = "MiniIconsRed" },
			Field = { hl = "MiniIconsGreen" },
			File = { hl = "MiniIconsBlue" },
			Folder = { hl = "MiniIconsBlue" },
			Function = { hl = "MiniIconsBlue" },
			Interface = { hl = "MiniIconsYellow" },
			Key = { hl = "MiniIconsPurple" },
			Keyword = { hl = "MiniIconsPurple" },
			Method = { hl = "MiniIconsBlue" },
			Module = { hl = "MiniIconsYellow" },
			Namespace = { hl = "MiniIconsYellow" },
			Null = { hl = "MiniIconsGrey" },
			Number = { hl = "MiniIconsOrange" },
			Object = { hl = "MiniIconsYellow" },
			Operator = { hl = "MiniIconsPurple" },
			Package = { hl = "MiniIconsYellow" },
			Property = { hl = "MiniIconsGreen" },
			Reference = { hl = "MiniIconsRed" },
			Snippet = { hl = "MiniIconsGreen" },
			String = { hl = "MiniIconsGreen" },
			Struct = { hl = "MiniIconsYellow" },
			Text = { hl = "MiniIconsGrey" },
			TypeParameter = { hl = "MiniIconsYellow" },
			Unit = { hl = "MiniIconsOrange" },
			Value = { hl = "MiniIconsOrange" },
			Variable = { hl = "MiniIconsRed" },
		})

		icons.mock_nvim_web_devicons()
	end },
}
