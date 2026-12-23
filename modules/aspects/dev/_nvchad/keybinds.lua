require "nvchad.mappings"
vim.lsp.enable({
	"lua_ls",
	"clangd",
	"fortls",
	"tinymist",
	"basedpyright",
	"nixd",
	"bashls",
	"ts_ls",
	"vue_ls",
	"jsonls",
	"cssls",
	"html",
  "markdown",
  "markdown_inline"
})

vim.lsp.config("ltex_plus", {
  cmd = {"ltex-ls-plus"},
  filetypes = {"tex", "plaintex", "bib", "markdown", "typst", "typ" },
  settings = {
    ltex = {
      language = "en-GB",
      additionalRules = {enablePickyRules = true,}
    }
  };
})
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  callback = function()
    pcall(vim.keymap.del, "n", ";")
  end,
})
vim.lsp.enable("ltex_plus")
