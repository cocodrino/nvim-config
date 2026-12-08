local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    javascript = { "biome", "prettier", stop_after_first = true },
    javascriptreact = { "biome", "prettier", stop_after_first = true },
    typescript = { "biome", "prettier", stop_after_first = true },
    typescriptreact = { "biome", "prettier", stop_after_first = true },
    json = { "biome", "prettier", stop_after_first = true },
    jsonc = { "biome", "prettier", stop_after_first = true },
    css = { "biome", "prettier", stop_after_first = true },
    kotlin = { "ktlint" },
    rust = { "rustfmt" },
  },

  default_format_opts = {
    lsp_format = "fallback",
  },

  format_on_save = function(bufnr)
    if vim.bo[bufnr].filetype ~= "rust" then
      return
    end
    return { timeout_ms = 500 }
  end,
}

return options
