vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

-- Load manual dari opt/
vim.cmd("packadd nvim-treesitter")

local ok, treesitter = pcall(require, "nvim-treesitter")
if not ok then
	vim.notify("nvim-treesitter belum terinstall / belum ke-load", vim.log.levels.WARN)
	return
end

-- Branch `main` nvim-treesitter tidak lagi pakai `ensure_installed` / `highlight`.
-- Parser di-install lewat install(), highlight diaktifkan lewat vim.treesitter.start().
local parsers = {
	"lua",
	"vim",
	"vimdoc",
	"javascript",
	"typescript",
	"tsx",
	"vue",
	"svelte",
	"html",
	"css",
	"scss",
	"json",
	"markdown",
	"markdown_inline",
	"go",
	"gomod",
	"gowork",
	"gosum",
}

treesitter.setup({
	install_dir = vim.fn.stdpath("data") .. "/site",
})

-- Async; hanya install yang belum ada
treesitter.install(parsers)

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match) or args.match
		if not vim.treesitter.language.add(lang) then
			return
		end

		-- Highlight
		pcall(vim.treesitter.start, args.buf, lang)

		-- Indent berbasis treesitter
		vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end,
})
