{
  pkgs,
  hostname,
  username,
  version,
  ...
}: {
  nix = {
    settings = {
      auto-allocate-uids = true;
      extra-system-features = ["uid-range" "devnet"];
      experimental-features = [
        "auto-allocate-uids"
        "cgroups"
        "nix-command"
        "flakes"
        "pipe-operators"
      ];
      trusted-users = ["root" username];
      extra-sandbox-paths = ["/dev/net"];
    };
    gc = {
      automatic = true;
      randomizedDelaySec = "14m";
      options = "--delete-older-than 4d";
    };
  };

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      limine = {
        enable = true;
        maxGenerations = 5;
        style = {
          interface = {
            helpHidden = true;
            resolution = "3440x1440";
          };
        };
      };
      timeout = 1;
    };
    tmp.cleanOnBoot = true;
    plymouth.enable = true;
    kernelParams = ["quiet" "splash"];
  };

  networking = {
    hostName = hostname;
    networkmanager.enable = true;
  };

  time.timeZone = "Europe/Warsaw";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };

  console.keyMap = "pl2";

  users.users.pawel_chabros = {
    isNormalUser = true;
    initialPassword = "123";
    extraGroups = [
      "audio"
      "docker"
      "lp"
      "networkmanager"
      "scanner"
      "wheel"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      _1password-cli
      _1password-gui
      clamav
      claude-code
      discord
      fd
      flake-du
      grim
      hyprcursor
      hyprpaper
      jq
      libreoffice
      marp-cli
      nautilus
      nix-diff
      nix-tree
      pavucontrol
      playerctl
      ripgrep
      sbctl
      simple-scan
      slurp
      spotify
      tldr
      tree
      ueberzugpp
      unzip
      wl-clipboard
      xdg-utils
    ];
  };

  security = {
    rtkit.enable = true;
    pki.caCertificateBlacklist = [
      "Comodo AAA Services root"
    ];
  };

  hardware = {
    sane = {
      enable = true;
      extraBackends = [pkgs.hplipWithPlugin];
    };
    printers = {
      ensurePrinters = [
        {
          name = "hp-envy_4500_series";
          location = "Home";
          deviceUri = "usb://HP/ENVY%204500%20series?serial=CN4AG121B905X4&interface=1";
          model = "HP/hp-envy_4500_series.ppd.gz";
          ppdOptions = {
            PageSize = "A4";
          };
        }
      ];
      ensureDefaultPrinter = "hp-envy_4500_series";
    };
  };

  services = {
    printing = {
      enable = true;
      drivers = [pkgs.hplip];
    };
    udisks2.enable = true;
    dbus.enable = true;
    clamav = {
      daemon.enable = true;
      scanner.enable = true;
      updater.enable = true;
    };
    greetd = {
      enable = true;
      settings = rec {
        initial_session = {
          command = "$HOME/.dotfiles/users/pawel_chabros/hyprland/config/starthl";
          user = "pawel_chabros";
        };
        default_session = initial_session;
      };
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
      jack.enable = true;
    };
    xremap = {
      enable = true;
      withWlroots = true;
      watch = true;
      config = {
        modmap = [
          {
            remap = {
              "CapsLock" = {
                alone = [
                  "Shift_L"
                  "Semicolon"
                ];
                held = "Alt_L";
              };
              "Enter" = {
                alone = "Enter";
                held = "Ctrl_L";
              };
              "Tab" = {
                alone = "Tab";
                held = "Super_L";
              };
            };
          }
        ];
      };
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [xdg-desktop-portal-gtk];
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [
      (final: prev: {
        simple-scan = prev.simple-scan.overrideAttrs (old: {
          nativeBuildInputs = (old.nativeBuildInputs or []) ++ [prev.makeWrapper];
          postInstall =
            (old.postInstall or "")
            + ''
              wrapProgram $out/bin/simple-scan \
                --prefix LD_LIBRARY_PATH : "${prev.hplipWithPlugin}/lib/sane"
            '';
        });
      })
    ];
  };

  documentation = {
    dev.enable = true;
    man.cache.enable = true;
  };

  environment = {
    localBinInPath = true;
    sessionVariables = {
      WLR_NO_HARDWARE_CURSORS = "1";
    };
    systemPackages = with pkgs; [
      man-pages
      man-pages-posix
      wget
      udiskie
    ];
    pathsToLink = ["/share/zsh"];
  };

  fonts.packages = with pkgs; [
    corefonts
    nerd-fonts._0xproto
    nerd-fonts.jetbrains-mono
    recursive
    roboto-mono
    vista-fonts
  ];

  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
    };
    nix-ld.enable = true;
    nm-applet.enable = true;
    zsh.enable = true;
  };

  systemd.user.services.kanshi = {
    description = "kanshi daemon";
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.kanshi}/bin/kanshi -c kanshi_config_file";
    };
  };

  virtualisation.docker.enable = true;

  system.stateVersion = version;
}
