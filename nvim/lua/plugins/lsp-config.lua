return {
	-- Mason: Package manager for LSP, DAP, linters, and formatters
	{
		"williamboman/mason.nvim",
		lazy = false,
		config = function()
			require("mason").setup()
		end,
	},
	-- Mason LSPConfig: Bridge between Mason and nvim-lspconfig
	{
		"williamboman/mason-lspconfig.nvim",
		lazy = false,
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"lua_ls",
					"ts_ls",
					"html",
					"cssls",
					"jsonls",
					"eslint",
				},
				automatic_installation = true,
			})
		end,
	},
	-- LSP Configuration
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()
			local lspconfig = require("lspconfig")

			-- Common LSP config setup function
			local function setup_lsp(server, custom_opts)
				local opts = {
					capabilities = capabilities,
				}

				if custom_opts then
					for k, v in pairs(custom_opts) do
						opts[k] = v
					end
				end

				lspconfig[server].setup(opts)
			end

			-- JavaScript/TypeScript
			setup_lsp("ts_ls", {
				on_attach = function(client, _)
					-- Disable formatting in favor of specialized formatters
					client.server_capabilities.documentFormattingProvider = false
				end,
			})

			-- Frontend/Web development
			setup_lsp("html")
			setup_lsp("jsonls")
			setup_lsp("cssls")
			setup_lsp("eslint")
			setup_lsp("biome")

			-- Other languages
			setup_lsp("lua_ls", {
				settings = {
					Lua = {
						diagnostics = {
							globals = { "vim" },
						},
					},
				},
			})
			setup_lsp("gopls")

			-- Perl LSP setup
			setup_lsp("perlpls", {
				settings = {
					perl = {
						perlInc = {
							"src/binaries/sfwww/perl/",
							"src/binaries/sfwww/perl/t/",
							"/Users/tanimish/Perforce/tanimish_7_8_MAIN/src/binaries/sfwww/perl/",
              "/Users/tanimish/Perforce/tanimish_10_0_MAIN/src/binaries/sfwww/perl/",
						},
						logging = true,
					},
				},
			})

			-- Diagnostics configuration
			vim.diagnostic.config({
				virtual_text = false,  -- Disable inline diagnostic messages
				open_float = true,     -- Show diagnostics in floating window
			})

			-- Show diagnostics on hover
			vim.o.updatetime = 250  -- Faster update time for better UX
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = vim.api.nvim_create_augroup("float_diagnostic", { clear = true }),
				callback = function()
					vim.diagnostic.open_float(nil, { focus = false })
				end,
			})

			-- LSP keymaps are defined in lspsaga.lua
		end,
	},
}
