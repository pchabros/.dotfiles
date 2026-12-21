{
  description = "System configuration";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kolide-launcher = {
      url = "github:/kolide/nix-agent/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    globalprotect-openconnect = {
      url = "github:yuezk/GlobalProtect-openconnect";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xremap = {
      url = "github:xremap/nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-colors.url = "github:misterio77/nix-colors";
    # Neovim
    vsrocq-nvim = {
      url = "github:tomtomjhj/vsrocq.nvim";
      flake = false;
    };
    man-nvim = {
      url = "github:moniquelive/man.nvim";
      flake = false;
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    agenix,
    kolide-launcher,
    globalprotect-openconnect,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    username = "pawel_chabros";
    inherit (nixpkgs) lib;

    configs = {
      nixos = {
        main-monitor = "HDMI-A-1";
        side-monitor = "DP-1";
        version = "23.11"; # TODO: Try to fix for "26.05"
      };
      solaris = {
        main-monitor = "DP-1";
        side-monitor = "HDMI-A-1";
        version = "23.11";
      };
    };
    buildNixOS = hostname: {
      main-monitor,
      side-monitor,
      version,
    }: let
      is-laptop = hostname == "nixos";
    in
      lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs system hostname username version agenix;
        };
        modules = [
          inputs.xremap.nixosModules.default
          agenix.nixosModules.default
          kolide-launcher.nixosModules.kolide-launcher
          globalprotect-openconnect.nixosModules.default
          ./system/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              extraSpecialArgs = {
                inherit
                  inputs
                  username
                  is-laptop
                  main-monitor
                  side-monitor
                  ;
              };
              users.${username}.imports = [./users/${username}/home.nix];
            };
          }
        ];
      };
  in {
    nixosConfigurations = lib.mapAttrs buildNixOS configs;
  };
}
