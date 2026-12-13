-- Filetype detection Neovim does not ship.
--
-- Neovim already maps .wgsl, .nix and .svelte to their own filetypes, so only JSON-LD is
-- missing. JSON-LD is JSON with a linked-data convention, so it takes the json filetype and
-- gets the json parser, the json language server and the json formatter for free.
vim.filetype.add({
	extension = {
		jsonld = "json",
	},
})
