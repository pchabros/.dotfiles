{
  programs = {
    fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultCommand = "rg --files --hidden --glob '!.git'";
      fileWidget = {
        command = "fd --type f --hidden";
        options = ["--preview 'head {}'"];
      };
      changeDirWidget.options = ["--preview 'tree -C {} | head -200'"];
    };
  };
}
