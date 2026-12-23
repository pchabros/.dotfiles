{
  pkgs,
  config,
  ...
}: {
  programs = {
    zsh = {
      enable = true;
      initContent = builtins.readFile ./config/.zshrc;
      dotDir = "${config.home.homeDirectory}/.config/.zsh";
      autosuggestion.enable = true;
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      autocd = true;
      sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
        TERM = "xterm-256color";
        ZSH_TMUX_AUTOSTART = true;
        ZSH_TMUX_CONFIG = "$HOME/.config/tmux/tmux.conf";
      };
      history = {
        ignoreDups = true;
        save = 100000;
        size = 100000;
      };
      prezto = {
        enable = true;
        editor = {
          keymap = "vi";
          promptContext = true;
          dotExpansion = true;
        };
      };
      plugins = let
        omz = "${pkgs.oh-my-zsh}/share/oh-my-zsh";
      in [
        {
          name = "omz-lib-git";
          src = "${omz}/lib";
          file = "git.zsh";
        }
        {
          name = "omz-git";
          src = "${omz}/plugins/git";
          file = "git.plugin.zsh";
        }
        {
          name = "omz-tmux";
          src = "${omz}/plugins/tmux";
          file = "tmux.plugin.zsh";
        }
        {
          name = "zsh-nix-shell";
          file = "nix-shell.plugin.zsh";
          src = pkgs.fetchFromGitHub {
            owner = "chisui";
            repo = "zsh-nix-shell";
            rev = "v0.8.0";
            sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
          };
        }
      ];
    };
  };
  xdg.configFile = {"zsh/aliases".text = builtins.readFile ./config/aliases;};
}
