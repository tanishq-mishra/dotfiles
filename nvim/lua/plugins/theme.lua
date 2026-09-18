local function system_uses_dark_theme()
	local defaults = "/usr/bin/defaults"
	if vim.fn.executable(defaults) ~= 1 then
		return vim.o.background == "dark"
	end

	local ok, process = pcall(vim.system, { defaults, "read", "-g", "AppleInterfaceStyle" }, { text = true })
	if not ok then
		return vim.o.background == "dark"
	end

	local result = process:wait()
	return result.code == 0 and vim.trim(result.stdout or "") == "Dark"
end

local function apply_theme()
	local background = system_uses_dark_theme() and "dark" or "light"
	if vim.o.background == background and vim.g.colors_name == "jellybeans" then
		return
	end

	vim.o.background = background
	vim.cmd.colorscheme("jellybeans")
end

return {
	"wtfox/jellybeans.nvim",
	lazy = false,
	priority = 1000,
	opts = {
		background = {
			dark = "jellybeans", -- default dark palette
			light = "jellybeans_muted_light", -- default light palette
		},
	},
	config = function(_, opts)
		require("jellybeans").setup(opts)
		apply_theme()

		vim.api.nvim_create_autocmd("FocusGained", {
			group = vim.api.nvim_create_augroup("system_theme", { clear = true }),
			desc = "Match the colorscheme to the macOS appearance",
			-- Let ColorScheme listeners rebuild plugin highlight groups immediately.
			nested = true,
			callback = apply_theme,
		})
	end,
}
