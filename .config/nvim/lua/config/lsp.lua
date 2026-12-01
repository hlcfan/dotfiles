local utils_ok, utils = pcall(require, "utils")
if not utils_ok then
  return
end

local ok, lspkind = pcall(require, "lspkind")
if not ok then
  return
end

lspkind.init({
  symbol_map = {
    Copilot = "",
  },
})

local capabilities = {
  textDocument = {
    foldingRange = {
      dynamicRegistration = false,
      lineFoldingOnly = true,
    },
  },
}

capabilities = require("blink.cmp").get_lsp_capabilities(capabilities)

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- Go
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      experimentalPostfixCompletions = true,
      analyses = {
        unusedparams = true,
        shadow = true,
      },
      staticcheck = true,
      gofumpt = true,
    },
  },
  init_options = {
    usePlaceholders = true,
  },
})

vim.lsp.config("elixirls", {
  cmd = { vim.fn.expand("~/bin/expert_darwin_arm64") },
})

vim.lsp.config("rust_analyzer", {
  on_attach = function(client, bufnr)
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end,
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
      diagnostics = {
        disabled = { "unlinked-file" },
        experimental = {
          enable = true, -- Often required for certain diagnostics settings
        },
      },
      imports = {
        granularity = {
          group = "module",
        },
        prefix = "self",
      },
      cargo = {
        buildScripts = {
          enable = true,
        },
      },
      procMacro = {
        enable = true,
      },
    },
  },
})

-- TypeScript / JavaScript
-- typescript-language-server uses the workspace's node_modules/typescript when
-- it exists. Old versions (e.g. 2.x) cannot parse optional chaining and report
-- "':' expected". Fall back to the TypeScript bundled with Mason in that case.
local MIN_WORKSPACE_TS_MAJOR = 4
local workspace_ts_major

vim.lsp.config("ts_ls", {
  before_init = function(params, config)
    local major = workspace_ts_major(config.root_dir)
    if major == nil or major >= MIN_WORKSPACE_TS_MAJOR then
      return
    end
    local bundled = vim.fn.stdpath("data") .. "/mason/packages/typescript-language-server/node_modules/typescript/lib"
    if vim.fn.isdirectory(bundled) == 0 then
      return
    end
    params.initializationOptions = vim.tbl_deep_extend("force", params.initializationOptions or {}, {
      tsserver = { path = bundled },
    })
  end,
})

workspace_ts_major = function(root_dir)
  if not root_dir then
    return nil
  end
  local pkg = vim.fs.joinpath(root_dir, "node_modules/typescript/package.json")
  local ok, lines = pcall(vim.fn.readfile, pkg)
  if not ok then
    return nil
  end
  local decoded_ok, decoded = pcall(vim.json.decode, table.concat(lines, "\n"))
  if not decoded_ok or type(decoded.version) ~= "string" then
    return nil
  end
  return tonumber(decoded.version:match("^(%d+)"))
end
