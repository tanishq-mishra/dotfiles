return {
	"guillemaru/perfnvim",
	config = function()
		local change_helpers = require("perfnvim.helpers.change_helpers")
		local annotate_signs = change_helpers._AnnotateSigns
		local perfnvim = require("perfnvim")

		-- perfnvim otherwise runs `p4 diff` for every normal buffer, including Git worktrees.
		if type(annotate_signs) == "function" then
			change_helpers._AnnotateSigns = function()
				local file_path = vim.api.nvim_buf_get_name(0)
				if file_path ~= "" and vim.fs.root(file_path, ".git") then
					return
				end

				annotate_signs()
			end
		end

		perfnvim.setup()

		vim.keymap.set("n", "<leader>pa", function()
			perfnvim.P4add()
		end, { noremap = true, silent = true, desc = "'p4 add' current buffer" })
		vim.keymap.set("n", "<leader>pe", function()
			perfnvim.P4edit()
		end, { noremap = true, silent = true, desc = "'p4 edit' current buffer" })
		vim.keymap.set("n", "<leader>pu", function()
			local file_path = vim.api.nvim_buf_get_name(0)
			if file_path == "" then
				vim.notify("Cannot revert an unnamed buffer", vim.log.levels.WARN)
				return
			end
			if vim.fn.executable("p4") ~= 1 then
				vim.notify("The Perforce CLI is not available in PATH", vim.log.levels.ERROR)
				return
			end

			local result = vim.system({ "p4", "revert", "-a", file_path }, { text = true }):wait()
			local output = vim.trim((result.code == 0 and result.stdout or result.stderr) or "")
			local level = result.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR

			vim.notify(output ~= "" and output or "p4 revert produced no output", level)
		end, { noremap = true, silent = true, desc = "Revert if unchanged" })
		vim.keymap.set("n", "<leader>pj", function()
			perfnvim.P4next()
		end, { noremap = true, silent = true, desc = "Jump to next changed line" })
		vim.keymap.set("n", "<leader>pk", function()
			perfnvim.P4prev()
		end, { noremap = true, silent = true, desc = "Jump to previous changed line" })
		vim.keymap.set("n", "<leader>po", function()
			perfnvim.P4opened()
		end, { noremap = true, silent = true, desc = "'p4 opened' (telescope)" })
	end,
}
