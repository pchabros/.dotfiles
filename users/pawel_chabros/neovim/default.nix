{
  pkgs,
  inputs,
  ...
}: let
  vimPlugins =
    pkgs.vimPlugins
    // {
      mini-indentscope = pkgs.vimUtils.buildVimPlugin {
        name = "mini-indentscope";
        src = inputs.mini-indentscope;
      };
      mini-bufremove = pkgs.vimUtils.buildVimPlugin {
        name = "mini-bufremove";
        src = inputs.mini-bufremove;
      };
      cutlass = pkgs.vimUtils.buildVimPlugin {
        name = "cutlass";
        src = inputs.cutlass;
      };
      csvview = pkgs.vimUtils.buildVimPlugin {
        name = "csvview";
        src = inputs.csvview;
      };
      yaml-companion-nvim = pkgs.vimUtils.buildVimPlugin {
        name = "yaml-companion-nvim";
        src = inputs.yaml-companion-nvim;
      };
      vsrocq-nvim = pkgs.vimUtils.buildVimPlugin {
        name = "vsrocq-nvim";
        src = inputs.vsrocq-nvim;
      };
      man-nvim = pkgs.vimUtils.buildVimPlugin {
        name = "man-nvim";
        src = inputs.man-nvim;
      };
    };
in {
  programs.neovim = {
    enable = true;
    vimdiffAlias = true;
    withRuby = false;
    withPython3 = true;
    plugins = with vimPlugins; [
      cmp-buffer
      cmp-nvim-lsp
      cmp-path
      cmp_luasnip
      Coqtail
      {
        plugin = vsrocq-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/vsrocq-nvim.lua}
        '';
      }
      dressing-nvim
      git-conflict-nvim
      lazygit-nvim
      lens-vim
      lsp-zero-nvim
      luasnip
      markdown-preview-nvim
      nui-nvim
      # nvim-gdb
      nvim-nio
      nvim-notify
      nvim-web-devicons
      plenary-nvim
      vim-just
      vim-nix
      vim-tmux-navigator
      vim-dadbod
      vim-dadbod-ui
      vim-dadbod-completion
      which-key-nvim
      tagalong-vim
      targets-vim
      haskell-tools-nvim
      rest-nvim
      vim-easy-align
      SchemaStore-nvim
      yaml-companion-nvim
      {
        plugin = nvim-dap;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/nvim-dap.lua}
        '';
      }
      nvim-dap-ui
      nvim-dap-python
      nvim-dap-go
      {
        plugin = cornelis;
        type = "viml";
        config = ''
          ${builtins.readFile ./config/plugins/cornelis.vim}
        '';
      }
      {
        plugin = nvim-highlight-colors;
        type = "lua";
        config = ''
          require('nvim-highlight-colors').setup()
        '';
      }
      {
        plugin = nord-nvim;
        type = "lua";
        config = ''
          vim.cmd("colorscheme nord")
          vim.cmd("hi WinSeparator guifg=#373e4d")
        '';
      }
      {
        plugin = nvim-autopairs;
        type = "lua";
        config = ''
          require('nvim-autopairs').setup()
        '';
      }
      {
        plugin = comment-nvim;
        type = "lua";
        config = ''
          require("Comment").setup()
        '';
      }
      {
        plugin = neodev-nvim;
        type = "lua";
        config = ''
          require("neodev").setup({
            library = { plugins = { "neotest" }, types = true },
          })
        '';
      }
      {
        plugin = cutlass;
        type = "lua";
        config = ''
          require("cutlass").setup({ cut_key = "z" })
        '';
      }
      {
        plugin = todo-comments-nvim;
        type = "lua";
        config = ''
          require("todo-comments").setup()
        '';
      }
      {
        plugin = csvview;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/csvview.lua}
        '';
      }
      {
        plugin = diffview-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/diffview-nvim.lua}
        '';
      }
      {
        plugin = mini-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/mini-nvim.lua}
        '';
      }
      {
        plugin = nvim-treesitter.withAllGrammars;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/treesitter.lua}
        '';
      }
      {
        plugin = nvim-treesitter-textobjects;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/nvim-treesitter-textobjects.lua}
        '';
      }
      {
        plugin = vim-bookmarks;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/vim-bookmarks.lua}
        '';
      }
      telescope-vim-bookmarks-nvim
      {
        plugin = auto-session;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/auto-session.lua}
        '';
      }
      {
        plugin = none-ls-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/none-ls-nvim.lua}
        '';
      }
      {
        plugin = flash-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/flash-nvim.lua}
        '';
      }
      {
        plugin = mini-bufremove;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/mini-bufremove.lua}
        '';
      }
      {
        plugin = mini-indentscope;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/mini-indentscope.lua}
        '';
      }
      {
        plugin = nvim-cmp;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/nvim-cmp.lua}
        '';
      }
      {
        plugin = nvim-lspconfig;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/nvim-lspconfig.lua}
        '';
      }
      {
        plugin = telescope-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/telescope-nvim.lua}
        '';
      }
      {
        plugin = man-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/man-nvim.lua}
        '';
      }
      {
        plugin = undotree;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/undotree.lua}
        '';
      }
      {
        plugin = trouble-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/trouble-nvim.lua}
        '';
      }
      {
        plugin = bufferline-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/bufferline-nvim.lua}
        '';
      }
      {
        plugin = noice-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/noice-nvim.lua}
        '';
      }
      {
        plugin = neo-tree-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/neo-tree-nvim.lua}
        '';
      }
      {
        plugin = nvim-spectre;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/nvim-spectre.lua}
        '';
      }
      {
        plugin = gitsigns-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/gitsigns-nvim.lua}
        '';
      }
      {
        plugin = vim-illuminate;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/vim-illuminate.lua}
        '';
      }
      {
        plugin = indent-blankline-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/indent-blankline-nvim.lua}
        '';
      }
      {
        plugin = friendly-snippets;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/friendly-snippets.lua}
        '';
      }
      {
        plugin = iron-nvim;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/iron-nvim.lua}
        '';
      }
      {
        plugin = neotest;
        type = "lua";
        config = ''
          ${builtins.readFile ./config/plugins/neotest.lua}
        '';
      }
      neotest-jest
      neotest-python
      FixCursorHold-nvim
    ];
    extraPackages = with pkgs; [
      # haskellPackages.agda-language-server
      alejandra
      cornelis
      cppcheck
      deadnix
      delve
      docker-compose-language-service
      dockerfile-language-server
      emmet-ls
      gcc
      gdb
      gitlab-ci-ls
      go
      gopls
      gotools
      golangci-lint
      golangci-lint-langserver
      luaPackages.tree-sitter-cli
      haskell-language-server
      haskellPackages.hoogle
      haskellPackages.fast-tags
      haskellPackages.haskell-debug-adapter
      haskellPackages.ghci-dap
      helm-ls
      kube-linter
      luajitPackages.jsregexp
      nginx-config-formatter
      nginx-language-server
      nixd
      nixfmt
      bash-language-server
      eslint
      nodejs
      postgres-language-server
      postgresql
      prettierd
      pyright
      python3Packages.python-lsp-server
      python3Packages.pylsp-mypy
      ripgrep
      ruff
      shellcheck
      shfmt
      statix
      stylua
      lua-language-server
      tailwindcss-language-server
      terraform
      terraform-ls
      (tflint.withPlugins (p: [p.tflint-ruleset-aws]))
      tombi
      trivy
      typescript-language-server
      vscode-langservers-extracted
      wl-clipboard
      yaml-language-server
      zizmor
    ];
    initLua = ''
      ${builtins.readFile ./config/utils.lua}
      ${builtins.readFile ./config/autocmds.lua}
      ${builtins.readFile ./config/keymaps.lua}
      ${builtins.readFile ./config/options.lua}
      ${builtins.readFile ./config/plugins/git.lua}
    '';
  };
  xdg.configFile = {
    "nvim/after".source = ./config/after;
    "nvim/snippets".source = ./config/snippets;
  };
  home.file.".tflint.hcl".text = ''
    plugin "aws" {
      enabled = true
    }
  '';
}
