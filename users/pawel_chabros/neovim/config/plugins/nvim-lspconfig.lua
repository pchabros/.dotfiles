local lsp = require("lsp-zero")
local wk = require("which-key")
local capabilities = require("cmp_nvim_lsp").default_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

local set = vim.keymap.set

lsp.on_attach(function(client, bufnr)
  lsp.default_keymaps({ buffer = bufnr })
  client.server_capabilities.semanticTokensProvider = nil
  if client.server_capabilities.completion then
    require("completion").on_attach(client, bufnr)
  end
  if client.name == "ruff" then
    -- Disable hover in favor of Pyright
    client.server_capabilities.hoverProvider = false
  end
end)

wk.add({
  { "<leader>c", group = "Code" },
  { "<leader>w", group = "Workspace" }
})

set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })
set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    local opts = { buffer = ev.buf }
    set("n", "gD", vim.lsp.buf.declaration, opts)
    set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
    set("n", "H", vim.lsp.buf.hover, { buffer = ev.buf, silent = true })
    set("n", "<leader>co", ":OrganizeImports<CR>", { desc = "Organize imports" })
    set("n", "gi", vim.lsp.buf.implementation, opts)
    set("n", "<space>cs", vim.lsp.buf.signature_help, opts)
    set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, opts)
    set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, opts)
    set("n", "<space>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    set("n", "<space>D", vim.lsp.buf.type_definition, opts)
    set("n", "<space>cr", vim.lsp.buf.rename, { desc = "Rename" })
    set({ "n", "v" }, "<space>ca", vim.lsp.buf.code_action, { desc = "Code actions" })
    set("n", "gr", vim.lsp.buf.references, opts)
    set("n", "<space>cf", function()
      vim.lsp.buf.format({
        async = true,
        filter = function(client) return client.name ~= "ts_ls" and client.name ~= "gopls" end,
      })
    end, { desc = "Format" })
  end,
})

local configs = {
  agda_ls = {},
  -- angularls = {},
  bashls = {},
  cssls = {
    capabilities = capabilities,
    init_options = {
      provideFormatter = false,
    },
  },
  clangd = {
    on_attach = function(_, bufnr)
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end,
  },
  docker_compose_language_service = {},
  dockerls = {},
  emmet_ls = {},
  eslint = {
    settings = {
      codeActionOnSave = {
        enable = true,
        mode = "all"
      },
      format = false,
    },
  },
  gitlab_ci_ls = {},
  gopls = {},
  golangci_lint_ls = {},
  html = {
    capabilities = capabilities,
    init_options = {
      provideFormatter = false,
    },
  },
  lua_ls = {
    capabilities = capabilities,
    on_init = function(client)
      local path = client.workspace_folders[1].name
      if vim.loop.fs_stat(path .. '/.luarc.json') or vim.loop.fs_stat(path .. '/.luarc.jsonc') then return end
      client.config.settings.Lua = vim.tbl_deep_extend(
        'force',
        client.config.settings.Lua,
        {
          runtime = { version = 'LuaJIT' },
          workspace = {
            checkThirdParty = false,
            library = { vim.env.VIMRUNTIME }
          }
        }
      )
    end,
    settings = { Lua = {} }
  },
  nginx_language_server = {},
  nixd = {
    -- seeded so `before_init` can mutate the same table the client captured at create time
    settings = { nixd = {} },
    before_init = function(_, config)
      local dotfiles = vim.env.HOME .. "/.dotfiles"
      local root = config.root_dir or dotfiles
      local options = {}

      if vim.fs.normalize(root) == dotfiles then
        local host = '(builtins.getFlake "' .. dotfiles .. '").nixosConfigurations.' .. vim.fn.hostname()
        options.nixos = { expr = host .. ".options" }
        options["home-manager"] = { expr = host .. ".options.home-manager.users.type.getSubOptions []" }
      else
        local flake = root .. "/flake.nix"
        local src = vim.fn.filereadable(flake) == 1 and table.concat(vim.fn.readfile(flake), "\n") or ""
        if src:find("flake%-parts") then
          -- needs `debug = true` in the project's mkFlake module
          local debug = '(builtins.getFlake "' .. root .. '").debug'
          options["flake-parts"] = { expr = debug .. ".options" }
          options["flake-parts-perSystem"] = { expr = debug .. ".options.perSystem.type.getSubOptions []" }
        end
      end

      config.settings.nixd = {
        nixpkgs = { expr = 'import (builtins.getFlake "' .. dotfiles .. '").inputs.nixpkgs { }' },
        formatting = { command = { "alejandra" } },
        options = options,
      }
    end,
  },
  nushell = {},
  postgres_lsp = {},
  pyright = {
    settings = {
      pyright = {
        disableOrganizeImports = true,
      },
      python = {
        analysis = {
          -- lets the otter preamble for NixOS test scripts resolve `test_driver`
          extraPaths = { vim.g.nixos_test_driver_src },
        },
      },
    },
  },
  pyls = {
    plugins = {
      pyls_mypy = { enabled = true }
    }
  },
  r_language_server = {},
  ruff = {},
  tailwindcss = {
    settings = {
      tailwindCSS = {
        classFunctions = { "cva", "cx" },
      },
    },
  },
  terraformls = {
    root_markers = { { ".terraform.lock.hcl", ".terraform" }, { ".git", ".terraform-version" } },
  },
  tflint = {
    root_markers = { { ".terraform.lock.hcl", ".terraform" }, { ".git", ".terraform-version" } },
  },
  tombi = {},
  ts_ls = {
    commands = {
      OrganizeImports = {
        function()
          local params = {
            command = "_typescript.organizeImports",
            arguments = { vim.api.nvim_buf_get_name(0) },
            title = "",
          }
          vim.lsp.buf.execute_command(params)
        end,
        description = "Organize Imports",
      },
    },
  },
  yamlls = require("yaml-companion").setup({
    keys = {
      include_values = true,
    },
    modeline = {
      auto_add = {
        on_attach = true,
      },
      overwrite_existing = true,
      validate_urls = true,
    },
    cluster_crds = {
      fallback = true,
      auto_apply = "lsp",
    },
  }),
  helm_ls = {},
  zizmor = {},
  vsrocq = {},
}

for language, config in pairs(configs) do
  vim.lsp.config(language, config)
  vim.lsp.enable(language)
end

vim.api.nvim_set_hl(0, "LspInlayHint", { fg = "#6E7A92" })

vim.diagnostic.config({
  update_in_insert = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.HINT] = "",
      [vim.diagnostic.severity.INFO] = "",
    },
  },
})
