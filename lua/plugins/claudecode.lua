vim.pack.add({
	{ src = "https://github.com/coder/claudecode.nvim" },
})

local ok, claudecode = pcall(require, "claudecode")
if not ok then
	return
end

claudecode.setup({})

local map = vim.keymap.set
map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus Claude" })
map("v", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Kirim pilihan ke Claude" })
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Terima diff" })
map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Tolak diff" })
map({ "n", "t" }, "<M-c>", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude" })
