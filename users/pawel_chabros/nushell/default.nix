{
  programs = {
    nushell = {
      enable = true;
      loadSessionVariables = true;
      configFile.source = ./config/config.nu;
    };
    carapace = {
      enable = true;
      enableZshIntegration = false;
    };
  };
}
