vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
})

local capabilities = vim.lsp.protocol.make_client_capabilities()

local ok, blink = pcall(require, "blink.cmp")
if ok then
	capabilities = blink.get_lsp_capabilities(capabilities)
end

vim.diagnostic.config({
	virtual_text = true,
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
})

vim.lsp.config("lua_ls", {
	capabilities = capabilities,
	root_markers = {
		".luarc.json",
		".luarc.jsonc",
		".git",
		"init.lua",
	},
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				library = vim.api.nvim_get_runtime_file("", true),
			},
		},
	},
})

-- vue_ls (v3) hanya menangani HTML/CSS; TypeScript di .vue (goto definition,
-- references, hover, dll) diteruskan ke ts_ls, yang butuh @vue/typescript-plugin.
-- Cari plugin dari instalasi vue-language-server yang benar-benar terpakai
-- (Mason atau npm global) supaya versinya selalu sama dengan server.
local function vue_ts_plugin_path()
	local exe = vim.fn.exepath("vue-language-server")
	if exe == "" then
		return nil
	end
	-- .../node_modules/@vue/language-server/bin/vue-language-server.js
	local server_dir = vim.fs.dirname(vim.fs.dirname(vim.uv.fs_realpath(exe) or exe))
	for _, dir in ipairs({
		server_dir .. "/node_modules/@vue/typescript-plugin",
		vim.fs.dirname(server_dir) .. "/typescript-plugin",
	}) do
		if vim.uv.fs_stat(dir) then
			return dir
		end
	end
end

local vue_plugin = vue_ts_plugin_path()
if not vue_plugin then
	vim.notify("@vue/typescript-plugin tidak ditemukan; fitur TS di .vue tidak akan jalan", vim.log.levels.WARN)
end

vim.lsp.config("ts_ls", {
	capabilities = capabilities,
	init_options = {
		plugins = vue_plugin and {
			{
				name = "@vue/typescript-plugin",
				location = vue_plugin,
				languages = { "vue" },
			},
		} or {},
	},
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"vue",
	},
})

vim.lsp.config("vue_ls", {
	capabilities = capabilities,
})

vim.lsp.config("svelte", {
	capabilities = capabilities,
})

vim.lsp.config("tailwindcss", {
	capabilities = capabilities,
})

vim.lsp.config("eslint", {
	capabilities = capabilities,
})

vim.lsp.config("gopls", {
	capabilities = capabilities,
	settings = {
		gopls = {
			gofumpt = true,
			staticcheck = true,
			analyses = {
				unusedparams = true,
				shadow = true,
			},
		},
	},
})

vim.lsp.enable({
	"lua_ls",
	"ts_ls",
	"vue_ls",
	"svelte",
	"tailwindcss",
	"eslint",
	"gopls",
})
