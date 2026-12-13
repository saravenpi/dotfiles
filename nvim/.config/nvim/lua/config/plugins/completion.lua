return {
	{ url = "https://github.com/neovim/nvim-lspconfig", dependencies = { "hrsh7th/cmp-nvim-lsp" }, config = function()
		vim.lsp.config("*", {
			capabilities = require("cmp_nvim_lsp").default_capabilities(),
		})
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					diagnostics = { globals = { "vim" } },
				},
			},
		})

		-- nixd resolves real package and module options out of the flake that builds this
		-- machine, so editing ~/.dotfiles/nix completes every home-manager option.
		local uname = vim.uv.os_uname()
		local system = (uname.machine:match("arm") and "aarch64" or "x86_64")
			.. "-"
			.. (uname.sysname == "Darwin" and "darwin" or "linux")
		local dotfiles = vim.fn.expand("~/.dotfiles")
		local nixd_options = {
			home_manager = {
				expr = string.format(
					'(builtins.getFlake "%s").homeConfigurations."%s".options',
					dotfiles,
					system
				),
			},
		}
		if uname.sysname == "Darwin" then
			nixd_options.nixos = {
				expr = string.format(
					'(builtins.getFlake "%s").darwinConfigurations.%s.options',
					dotfiles,
					vim.uv.os_gethostname():gsub("%..*$", "")
				),
			}
		end
		vim.lsp.config("nixd", {
			settings = {
				nixd = {
					nixpkgs = { expr = "import <nixpkgs> {}" },
					options = nixd_options,
				},
			},
		})

		vim.lsp.enable({
			"lua_ls",
			"clangd",
			"rust_analyzer",
			"gopls",
			"ts_ls",
			"svelte",
			"bashls",
			"jsonls",
			"yamlls",
			"taplo",
			"nixd",
			"wgsl_analyzer",
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(ev)
				local buf = ev.buf
				local map = function(mode, lhs, rhs)
					vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true })
				end
				map("n", "gd", vim.lsp.buf.definition)
				map("n", "K", vim.lsp.buf.hover)
				map("n", "<leader>rn", vim.lsp.buf.rename)
			end,
		})
	end },
	{ url = "https://github.com/hrsh7th/nvim-cmp", dependencies = { "hrsh7th/cmp-nvim-lsp", "hrsh7th/cmp-path", "L3MON4D3/LuaSnip", "saadparwaiz1/cmp_luasnip" }, config = function()
		local cmp = require("cmp")
		local luasnip = require("luasnip")

		cmp.setup({
			snippet = {
				expand = function(args)
					luasnip.lsp_expand(args.body)
				end,
			},
			formatting = {
				format = function(entry, vim_item)
					local icons = {
						nvim_lsp = "🔧",
						luasnip = "📝",
						buffer = "📄",
						path = "📁",
						pebble = "🪨",
					}
					vim_item.kind = string.format("%s %s", icons[entry.source.name] or "•", vim_item.kind)
					vim_item.menu = string.format("[%s]", entry.source.name)
					return vim_item
				end,
			},
			mapping = cmp.mapping.preset.insert({
				["<CR>"] = cmp.mapping.confirm({ select = true }),
				["<Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_next_item()
					else
						fallback()
					end
				end, { "i", "s" }),
				["<S-Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					else
						fallback()
					end
				end, { "i", "s" }),
			}),
			sources = cmp.config.sources({
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
				{ name = "pebble", priority = 100 },
				{ name = "buffer" },
				{ name = "path" },
			}),
		})
	end },
	{ url = "https://github.com/hrsh7th/cmp-nvim-lsp" },
	{ url = "https://github.com/hrsh7th/cmp-path" },
	{ url = "https://github.com/L3MON4D3/LuaSnip" },
	{ url = "https://github.com/saadparwaiz1/cmp_luasnip" },
	{ url = "https://github.com/stevearc/conform.nvim", config = function()
		require("conform").setup({
			formatters_by_ft = {
				lua = { "stylua" },
				sh = { "shfmt" },
				nix = { "nixfmt" },
				toml = { "taplo" },
				yaml = { "prettier" },
				json = { "prettierd", "prettier", stop_after_first = true },
				svelte = { "prettier" },
				html = { "prettier" },
				css = { "prettier" },
				typescript = { "prettierd", "prettier", stop_after_first = true },
				typescriptreact = { "prettierd", "prettier", stop_after_first = true },
				javascript = { "prettierd", "prettier", stop_after_first = true },
				javascriptreact = { "prettierd", "prettier", stop_after_first = true },
			},
			formatters = {
				prettier = {
					command = function()
						local local_bin = vim.fs.joinpath(vim.uv.cwd(), "node_modules", ".bin", "prettier")
						return vim.uv.fs_stat(local_bin) and local_bin or "prettier"
					end,
					args = { "--stdin-filepath", "$FILENAME" },
				},
			},
		})
	end },
}
