require("nvchad.configs.lspconfig").defaults()

-- Re-enable LSP semantic tokens (NvChad los desactiva por defecto)
vim.lsp.config("*", { on_init = function(_, _) end })

local servers = { "html", "cssls" }
vim.lsp.enable(servers)

local pyright_bin = vim.fn.exepath "pyright-langserver"
if pyright_bin == "" then
  pyright_bin = "pyright-langserver"
end

local pyright_config = {
  name = "pyright",
  cmd = { pyright_bin, "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git", "pyrightconfig.json" },
  single_file_support = true,
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic",
        autoImportCompletions = true,
        diagnosticMode = "openFilesOnly",
        useLibraryCodeForTypes = true,
        inlayHints = {
          variableTypes = true,
          functionReturnTypes = false,
          callArgumentNames = false,
        },
      },
    },
  },
}

vim.lsp.config("pyright", pyright_config)
vim.lsp.enable("pyright")

-- Attach a buffers Python ya abiertos
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.bo[buf].filetype == "python" and #vim.lsp.get_clients({ bufnr = buf, name = "pyright" }) == 0 then
    vim.lsp.start(pyright_config, { bufnr = buf })
  end
end

local ts_ls_bin = vim.fn.exepath "typescript-language-server"
if ts_ls_bin == "" then
  ts_ls_bin = "typescript-language-server"
end

local ts_ls_config = {
  name = "ts_ls",
  cmd = { ts_ls_bin, "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
  single_file_support = true,
  settings = {
    typescript = {
      inlayHints = {
        includeInlayParameterNameHints = "literals",
        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        includeInlayFunctionParameterTypeHints = true,
        includeInlayVariableTypeHints = true,
        includeInlayPropertyDeclarationTypeHints = false,
        includeInlayFunctionLikeReturnTypeHints = false,
        includeInlayEnumMemberValueHints = false,
      },
    },
    javascript = {
      inlayHints = {
        includeInlayParameterNameHints = "literals",
        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        includeInlayFunctionParameterTypeHints = true,
        includeInlayVariableTypeHints = true,
        includeInlayPropertyDeclarationTypeHints = false,
        includeInlayFunctionLikeReturnTypeHints = false,
        includeInlayEnumMemberValueHints = false,
      },
    },
  },
}

vim.lsp.config("ts_ls", ts_ls_config)
vim.lsp.enable("ts_ls")

-- Attach a buffers TS/JS ya abiertos
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  local ft = vim.bo[buf].filetype
  if vim.tbl_contains(ts_ls_config.filetypes, ft) and #vim.lsp.get_clients({ bufnr = buf, name = "ts_ls" }) == 0 then
    vim.lsp.start(ts_ls_config, { bufnr = buf })
  end
end

-- Kotlin: LSP oficial de JetBrains (motor IntelliJ). Alpha, pero muy superior a fwcd.
-- Fallback: si falla, cambia el binario a "kotlin-language-server" y quita "--stdio".
local kotlin_bin = vim.fn.exepath "kotlin-lsp"
if kotlin_bin == "" then
  kotlin_bin = "kotlin-lsp"
end

local kotlin_config = {
  name = "kotlin_lsp",
  cmd = { kotlin_bin, "--stdio" },
  filetypes = { "kotlin" },
  root_markers = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", "pom.xml", ".git" },
  single_file_support = true,
}

vim.lsp.config("kotlin_lsp", kotlin_config)
vim.lsp.enable("kotlin_lsp")

-- rust-analyzer viene del componente rustup (no de Mason).
local ra_bin = vim.fn.exepath "rust-analyzer"
if ra_bin == "" then
  ra_bin = "rust-analyzer"
end

local rust_analyzer_config = {
  name = "rust_analyzer",
  cmd = { ra_bin },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", "rust-project.json", ".git" },
  single_file_support = true,
  settings = {
    ["rust-analyzer"] = {
      checkOnSave = true,
      cargo = { allFeatures = true },
    },
  },
}

vim.lsp.config("rust_analyzer", rust_analyzer_config)
vim.lsp.enable("rust_analyzer")

for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.bo[buf].filetype == "rust" and #vim.lsp.get_clients({ bufnr = buf, name = "rust_analyzer" }) == 0 then
    vim.lsp.start(rust_analyzer_config, { bufnr = buf })
  end
end

-- Attach a buffers Kotlin ya abiertos
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.bo[buf].filetype == "kotlin" and #vim.lsp.get_clients({ bufnr = buf, name = "kotlin_lsp" }) == 0 then
    vim.lsp.start(kotlin_config, { bufnr = buf })
  end
end

-- Preferencia global: <leader>lh la invierte y los buffers nuevos la respetan.
local inlay_hints_enabled = true

local function set_inlay_hints(enabled)
  inlay_hints_enabled = enabled
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) then
      vim.lsp.inlay_hint.enable(enabled, { bufnr = b })
    end
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local buf = args.buf
    -- Dibuja los inlay hints que el servidor ya ofrece (ts_ls, pyright, kotlin).
    vim.lsp.inlay_hint.enable(inlay_hints_enabled, { bufnr = buf })

    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = buf, desc = "LSP " .. desc })
    end

    map("gr", vim.lsp.buf.references, "references")
    map("<leader>ca", vim.lsp.buf.code_action, "code action")
    map("]d", vim.diagnostic.goto_next, "next diagnostic")
    map("[d", vim.diagnostic.goto_prev, "prev diagnostic")

    -- Grupo LSP bajo <leader>l
    map("<leader>ld", vim.lsp.buf.definition, "definition")
    map("<leader>lD", vim.lsp.buf.declaration, "declaration")
    map("<leader>lr", vim.lsp.buf.references, "references")
    map("<leader>lt", vim.lsp.buf.type_definition, "type definition")
    map("<leader>lR", vim.lsp.buf.rename, "rename")
    map("<leader>la", vim.lsp.buf.code_action, "code action")
    map("<leader>ll", vim.diagnostic.setloclist, "diagnostic loclist")
    map("<leader>ln", vim.diagnostic.goto_next, "next diagnostic")
    map("<leader>lp", vim.diagnostic.goto_prev, "prev diagnostic")
    map("<leader>ls", function()
      require("lsp_signature").toggle_float_win()
    end, "toggle signature help")
    map("<leader>lh", function()
      local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
      set_inlay_hints(enabled)
      vim.notify(enabled and "inlay hints: on" or "inlay hints: off")
    end, "toggle inlay hints")

    -- Limpiar atajos redundantes dejados por el default de NvChad
    pcall(vim.keymap.del, "n", "<leader>D", { buffer = buf })
    pcall(vim.keymap.del, "n", "<leader>ra", { buffer = buf })
  end,
})

-- read :h vim.lsp.config for changing options of lsp servers 
