local function ensure_node_tools_on_path()
	if vim.fn.executable("node") == 1 and vim.fn.executable("npm") == 1 then
		return
	end

	local fnm = vim.fn.exepath("fnm")
	if fnm == "" then
		for _, candidate in ipairs({ "/opt/homebrew/bin/fnm", "/usr/local/bin/fnm" }) do
			if vim.fn.executable(candidate) == 1 then
				fnm = candidate
				break
			end
		end
	end

	if fnm == "" then
		vim.notify("Node.js, npm, and fnm are unavailable; Mason package installs may fail", vim.log.levels.WARN)
		return
	end

	local ok, process = pcall(
		vim.system,
		{ fnm, "exec", "--using=default", "--", "node", "-p", "process.execPath" },
		{ text = true }
	)
	if not ok then
		vim.notify("Could not start FNM to resolve the default Node installation", vim.log.levels.WARN)
		return
	end

	local result = process:wait()
	if result.code ~= 0 then
		vim.notify("Could not resolve the default FNM Node installation", vim.log.levels.WARN)
		return
	end

	local node_path = vim.trim(result.stdout or "")
	if vim.fn.executable(node_path) ~= 1 then
		vim.notify("FNM returned an invalid Node executable", vim.log.levels.WARN)
		return
	end

	local node_bin = vim.fs.dirname(node_path)
	vim.env.PATH = node_bin .. ":" .. (vim.env.PATH or "")

	if vim.fn.executable("npm") ~= 1 then
		vim.notify("The default FNM installation does not provide npm", vim.log.levels.WARN)
	end
end

-- GUI apps do not inherit FNM's shell-managed Node path.
ensure_node_tools_on_path()

local mason_servers = {
	"cssls",
	"eslint",
	"html",
	"jsonls",
	"lua_ls",
	"ts_ls",
}

local perforce_root = vim.fs.joinpath(vim.fn.expand("~"), "Perforce")

local server_configs = {
	biome = {},
	cssls = {},
	eslint = {},
	gopls = {},
	html = {},
	jsonls = {},
	lua_ls = {
		settings = {
			Lua = {
				diagnostics = {
					globals = { "vim" },
				},
			},
		},
	},
	perlpls = {
		settings = {
			perl = {
				inc = {
					"src/binaries/sfwww/perl/",
					"src/binaries/sfwww/perl/t/",
					vim.fs.joinpath(perforce_root, "tanimish_7_8_MAIN", "src/binaries/sfwww/perl"),
					vim.fs.joinpath(perforce_root, "tanimish_10_0_MAIN", "src/binaries/sfwww/perl"),
				},
			},
		},
	},
	ts_ls = {
		on_attach = function(client)
			-- Formatting is handled by dedicated formatters.
			client.server_capabilities.documentFormattingProvider = false
		end,
	},
}

return {
	{
		"williamboman/mason-lspconfig.nvim",
		lazy = false,
		dependencies = {
			{
				"williamboman/mason.nvim",
				opts = {},
			},
			{
				"neovim/nvim-lspconfig",
				dependencies = {
					"hrsh7th/cmp-nvim-lsp",
				},
				config = function()
					local capabilities = require("cmp_nvim_lsp").default_capabilities()

					for server_name, config in pairs(server_configs) do
						vim.lsp.config(
							server_name,
							vim.tbl_deep_extend("force", { capabilities = capabilities }, config)
						)
					end

					vim.lsp.enable(vim.tbl_keys(server_configs))

					vim.diagnostic.config({
						virtual_text = false,
					})

					vim.opt.updatetime = 250
					vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
						group = vim.api.nvim_create_augroup("lsp_diagnostics", { clear = true }),
						desc = "Show diagnostics under the cursor",
						callback = function()
							vim.diagnostic.open_float({ focus = false })
						end,
					})
				end,
			},
		},
		opts = {
			ensure_installed = mason_servers,
		},
	},
}
