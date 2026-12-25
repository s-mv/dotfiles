local servers = {
	"clangd",
	"lua_ls",
	"ocamllsp",
	"pyright",
	"rust_analyzer",
	"svelteserver",
	"tailwind",
	"tsserver",
	"verible",
	"zls",
}

local max_filesize = 200 * 1024

for _, name in ipairs(servers) do
	local markers = vim.lsp.config[name].root_markers
	vim.lsp.config(name, {
		root_dir = function(bufnr, on_dir)
			if vim.fn.getfsize(vim.api.nvim_buf_get_name(bufnr)) > max_filesize then
				return
			end
			on_dir(markers and vim.fs.root(bufnr, markers))
		end,
	})
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp_keys", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client then
			return
		end

		local fzf = require("fzf-lua")
		local function map(lhs, rhs, mode)
			vim.keymap.set(mode or "n", lhs, rhs, { buffer = event.buf })
		end

		map("K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end)
		map("gi", fzf.lsp_implementations)
		map("<leader>D", fzf.lsp_typedefs)
		map("<leader>ds", fzf.lsp_document_symbols)
		map("<leader>ws", fzf.lsp_live_workspace_symbols)
		map("<leader>ca", function()
			fzf.lsp_code_actions({ silent = true })
		end)
		map("<leader>br", fzf.lsp_references)
		map("<leader>rn", vim.lsp.buf.rename)
		map("<C-h>", vim.lsp.buf.signature_help, "i")

		if client:supports_method("textDocument/definition") then
			map("gd", fzf.lsp_definitions)
			map("gD", fzf.lsp_declarations)
		end
		if client:supports_method("textDocument/documentColor") then
			map("grc", vim.lsp.document_color.color_presentation)
		end
	end,
})

vim.diagnostic.config({
	virtual_text = true,
	float = {
		focusable = false,
		style = "minimal",
		border = "rounded",
		source = "if_many",
		header = "",
		prefix = "",
		max_width = 80,
		wrap = true,
	},
})

vim.lsp.enable(servers)

vim.keymap.set("n", "<leader>lt", function()
	local enable = not vim.lsp.is_enabled(servers[1])
	vim.lsp.enable(servers, enable)
	print("LSP " .. (enable and "enabled" or "disabled"))
end)
