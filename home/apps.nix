{pkgs, config, lib, ...}: let
  alacrittyTheme = "${pkgs.alacritty-theme}/share/alacritty-theme";
  zellijAdaptive = pkgs.writeShellApplication {
    name = "zellij-adaptive";
    text = ''
      config=$(mktemp "''${TMPDIR:-/tmp}/zellij-config.XXXXXX")
      trap 'rm -f "$config"' EXIT
      ${pkgs.coreutils}/bin/cp "$HOME/.config/zellij/config.kdl" "$config"
      if /usr/bin/defaults read -g AppleInterfaceStyle 2>/dev/null | /usr/bin/grep -q Dark; then
        echo 'theme "everforest-dark"' >> "$config"
      else
        echo 'theme "everforest-light"' >> "$config"
      fi
      ZELLIJ_CONFIG_FILE="$config" ${pkgs.zellij}/bin/zellij "$@"
    '';
  };
  themeSwitch = pkgs.writeShellScript "everforest-theme-switch" ''
    sleep 1
    if /usr/bin/defaults read -g AppleInterfaceStyle 2>/dev/null | /usr/bin/grep -q Dark; then
      ${pkgs.coreutils}/bin/cp --remove-destination ${alacrittyTheme}/everforest_dark_medium.toml "$HOME/.config/alacritty/everforest.toml"
      ${pkgs.alacritty}/bin/alacritty msg config -w -1 \
        'colors.primary.background="#2d353b"' 'colors.primary.foreground="#d3c6aa"' \
        'colors.normal.black="#475258"' 'colors.normal.red="#e67e80"' 'colors.normal.green="#a7c080"' 'colors.normal.yellow="#dbbc7f"' 'colors.normal.blue="#7fbbb3"' 'colors.normal.magenta="#d699b6"' 'colors.normal.cyan="#83c092"' 'colors.normal.white="#d3c6aa"' \
        'colors.bright.black="#475258"' 'colors.bright.red="#e67e80"' 'colors.bright.green="#a7c080"' 'colors.bright.yellow="#dbbc7f"' 'colors.bright.blue="#7fbbb3"' 'colors.bright.magenta="#d699b6"' 'colors.bright.cyan="#83c092"' 'colors.bright.white="#d3c6aa"' \
        'colors.selection.background="#543a48"' 'colors.selection.text="#d3c6aa"' \
        'colors.search.matches.background="#a7c080"' 'colors.search.matches.foreground="#2d353b"' \
        'colors.search.focused_match.background="#e67e80"' 'colors.search.focused_match.foreground="#2d353b"' 2>/dev/null || true
      ${pkgs.fish}/bin/fish -c 'set -U fish_theme_mode dark'
      ${pkgs.zellij}/bin/zellij list-sessions | ${pkgs.gnugrep}/bin/grep -v EXITED | ${pkgs.gnused}/bin/sed 's/\x1b\[[0-9;]*m//g' | ${pkgs.gawk}/bin/awk '{print $1}' | while read -r session; do
        ${pkgs.zellij}/bin/zellij --session "$session" action set-dark-theme 2>/dev/null || true
      done
    else
      ${pkgs.coreutils}/bin/cp --remove-destination ${alacrittyTheme}/everforest_light_soft.toml "$HOME/.config/alacritty/everforest.toml"
      ${pkgs.alacritty}/bin/alacritty msg config -w -1 \
        'colors.primary.background="#f3ead3"' 'colors.primary.foreground="#5c6a72"' \
        'colors.normal.black="#5c6a72"' 'colors.normal.red="#f85552"' 'colors.normal.green="#8da101"' 'colors.normal.yellow="#dfa000"' 'colors.normal.blue="#3a94c5"' 'colors.normal.magenta="#df69ba"' 'colors.normal.cyan="#35a77c"' 'colors.normal.white="#d8d3ba"' \
        'colors.bright.black="#5c6a72"' 'colors.bright.red="#f85552"' 'colors.bright.green="#8da101"' 'colors.bright.yellow="#dfa000"' 'colors.bright.blue="#3a94c5"' 'colors.bright.magenta="#df69ba"' 'colors.bright.cyan="#35a77c"' 'colors.bright.white="#d8d3ba"' \
        'colors.selection.background="#e1e4bd"' 'colors.selection.text="#5c6a72"' \
        'colors.search.matches.background="#8da101"' 'colors.search.matches.foreground="#f3ead3"' \
        'colors.search.focused_match.background="#f85552"' 'colors.search.focused_match.foreground="#f3ead3"' 2>/dev/null || true
      ${pkgs.fish}/bin/fish -c 'set -U fish_theme_mode light'
      ${pkgs.zellij}/bin/zellij list-sessions | ${pkgs.gnugrep}/bin/grep -v EXITED | ${pkgs.gnused}/bin/sed 's/\x1b\[[0-9;]*m//g' | ${pkgs.gawk}/bin/awk '{print $1}' | while read -r session; do
        ${pkgs.zellij}/bin/zellij --session "$session" action set-light-theme 2>/dev/null || true
      done
    fi
  '';
in { 
  home.packages = with pkgs; [
    zellijAdaptive
    wget
    ripgrep
    httpie
    aws-vault
    htop
    btop
    gnupg
    mongodb-tools
    gh
    fx
    fd
    jq
    docker
    goose
    postgresql_16
    act
    tmux
    doggo
    ipcalc
    git-absorb
    mkcert
    nss.tools
    mergiraf
    presenterm
    git-who
    jujutsu
    yt-dlp
    clang-tools
    fq
    golangci-lint
    go-task
    harper
    opencode
    herdr
  ];

  programs.direnv.enable = true;

  programs.mise.enable = false;

  programs.zoxide.enable = true;

  programs.fzf = {
    enable = true;
    enableFishIntegration = false;
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "Monokai Extended";
    };
  };

  programs.helix = {
    enable = true;
  };

  programs.nix-index-database.comma.enable = true;

  programs.zellij = {
    enable = true;
    enableFishIntegration = false;
    attachExistingSession = false;
    exitShellOnExit = false;

    settings = {
      theme_dark = "everforest-dark";
      theme_light = "everforest-light";
    };

    extraConfig = ''
      show_startup_tips false
      show_release_notes false

      advanced_mouse_actions false

      keybinds {
        normal {
          unbind "Alt Left"
          unbind "Alt Right"
          unbind "Alt Up"
          unbind "Alt Down"

          bind "Super Left" { MoveFocusOrTab "left"; }
          bind "Super Right" { MoveFocusOrTab "right"; }
          bind "Super Up" { MoveFocus "up"; }
          bind "Super Down" { MoveFocus "down"; }
          bind "Alt 1" { GoToTab 1; }
          bind "Alt 2" { GoToTab 2; }
          bind "Alt 3" { GoToTab 3; }
          bind "Alt 4" { GoToTab 4; }
          bind "Alt 5" { GoToTab 5; }
          bind "Alt 6" { GoToTab 6; }
          bind "Alt 7" { GoToTab 7; }
          bind "Alt 8" { GoToTab 8; }
          bind "Alt 9" { GoToTab 9; }
        }
      }
    '';
  };

  programs.wezterm = {
    enable = false;
    extraConfig = ''
      local wezterm = require 'wezterm';
      local tabline = wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez");

      --tabline.setup({
      --  theme = 'GruvboxDark',
      --})

      return {
        font = wezterm.font_with_fallback {
          "JetBrainsMono Nerd Font Mono",
          "IosevkaTerm Nerd Font Mono",
          "Monaspace Krypton",
          "Monaspace Neon",
          "Rec Mono Linear",
          "Sudo",
        },
        font_size = 12,
        harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' },
        audible_bell = "Disabled",
        automatically_reload_config = true,
        window_decorations = "RESIZE",
        --color_scheme = "Catppuccin Mocha (Gogh)",
        color_scheme = "GruvboxDarkHard",
        force_reverse_video_cursor = true,
        visual_bell = {
          fade_in_function = 'EaseIn',
          fade_in_duration_ms = 150,
          fade_out_function = 'EaseOut',
          fade_out_duration_ms = 150,
          target = 'CursorColor',
        },
        default_prog = { '/etc/profiles/per-user/dor/bin/fish' },

        unix_domains = {
          {
            name = 'unix',
          },
        },
        default_gui_startup_args = { 'connect', 'unix' }
      }
    '';
  };

  programs.kitty = {
    enable = false;
    enableGitIntegration = false;
    shellIntegration.mode = "no-cursor";
    darwinLaunchOptions = [
      "--listen-on=unix:/tmp/kitty-socket"
    ];
    font = {
      name = "JetBrainsMono Nerd Font Mono";
    };
    themeFile = "Monokai";

    settings = {
      font_size = 12.0;
      disable_ligatures = "always";
      cursor = "none";
      cursor_shape = "block";
      cursor_blink_interval = 0;

      selection_foreground = "none";
      selection_background = "none";

      enable_audio_bell = false;
      visual_bell_duration = 0.2;

      tab_bar_edge = "top";
      tab_bar_style = "slant";
      tab_title_template = "{fmt.fg.red}{bell_symbol}{activity_symbol}{fmt.fg.tab}{tab.last_focused_progress_percent}{index}: {title}";

      hide_window_decorations = "titlebar-only";
      window_padding_width = 2;

      update_check_interval = 0;
    };

    extraConfig = ''
      map cmd+1 goto_tab 1
      map cmd+2 goto_tab 2
      map cmd+3 goto_tab 3
      map cmd+4 goto_tab 4
      map cmd+5 goto_tab 5 
      map cmd+6 goto_tab 6
      map cmd+7 goto_tab 7
      map cmd+8 goto_tab 8
      map cmd+9 goto_tab 9
      map cmd+0 goto_tab 10
    '';
  };

  programs.alacritty = {
    enable = true;
    theme = null;
    settings = {
      general.import = [ "~/.config/alacritty/everforest.toml" ];
      terminal = {
        shell = {
          program = "${pkgs.fish}/bin/fish";
          args = [
            "--login"
            "--interactive"
            "--init-command"
            "${pkgs.herdr}/bin/herdr"
          ];
        };
      };
      font = {
        normal = {
          family = "JetBrainsMono Nerd Font Mono";
          style = "Regular";
        };
        bold = {
          family = "JetBrainsMono Nerd Font Mono";
        };
        italic = {
          family = "JetBrainsMono Nerd Font Mono";
        };
        size = 12.0;
        builtin_box_drawing = true;
      };

      mouse.hide_when_typing = true;

      cursor = {
        style = {
          shape = "Block";
          blinking = "Never";
        };
        unfocused_hollow = false;
      };

      # Nord
     #  colors = {
     #    primary = {
     #      background = "#2e3440";
     #      foreground = "#d8dee9";
     #      dim_foreground = "#a5abb6";
     #    };
     #    cursor = {
     #      text = "#2e3440";
     #      cursor = "#d8dee9";
     #    };
     #    vi_mode_cursor = {
     #      text = "#2e3440";
     #      cursor = "#d8dee9";
     #    };
     #    selection = {
     #      text = "CellForeground";
     #      background = "#4c566a";
     #    };
     #    search = {
     #      matches = {
     #        foreground = "CellBackground";
     #        background = "#88c0d0";
     #      };
     #     # bar = {
     #     #   background = "#434c5e";
     #     #   foreground = "#d8dee9";
     #     # };
     #    };
     #    normal = {
     #      black = "#3b4252";
     #      red = "#bf616a";
     #      green = "#a3be8c";
     #      yellow = "#ebcb8b";
     #      blue = "#81a1c1";
     #      magenta = "#b48ead";
     #      cyan = "#88c0d0";
     #      white = "#e5e9f0";
     #    };
     #    bright = {
     #      black = "#4c566a";
     #      red = "#bf616a";
     #      green = "#a3be8c";
     #      yellow = "#ebcb8b";
     #      blue = "#81a1c1";
     #      magenta = "#b48ead";
     #      cyan = "#8fbcbb";
     #      white = "#eceff4";
     #    };
     #    dim = {
     #      black = "#373e4d";
     #      red = "#94545d";
     #      green = "#809575";
     #      yellow = "#b29e75";
     #      blue = "#68809a";
     #      magenta = "#8c738c";
     #      cyan = "#6d96a5";
     #      white = "#aeb3bb";
     #    };
     # };

      selection = {
        save_to_clipboard = true;
      };

      bell = {
        animation = "EaseOutExpo";
        duration = 200;
        color = "#ffffff";
      };

      window = {
        decorations = "Buttonless";
        padding = {
          x = 2;
          y = 2;
        };
        dynamic_padding = false;
        opacity = 1.0;
      };
      # Cmd+<n> -> emit the ESC <n> byte sequence (i.e. Alt+<n>) so Zellij's
      # `bind "Alt <n>"` catches it. macOS terminals don't forward Cmd to TUIs.
      # builtins.fromJSON is used because Nix strings have no \u escape, and a
      # literal "\\u001B" would be sent verbatim instead of as a real ESC byte.
      keyboard.bindings = [
        {
          key = "Enter";
          mods = "Alt";
          chars = builtins.fromJSON ''"\u001B[13;3u"'';
        }
      ] ++ map (n: {
        key = "Key${toString n}";
        mods = "Command";
        chars = builtins.fromJSON ''"\u001B${toString n}"'';
      }) [ 1 2 3 4 5 6 7 8 9 ];
    };
  };

  home.activation.alacrittyEverforestTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${pkgs.coreutils}/bin/cp --remove-destination ${alacrittyTheme}/everforest_dark_medium.toml "$HOME/.config/alacritty/everforest.toml"
  '';

  launchd.agents.everforest-theme = {
    enable = true;
    config = {
      KeepAlive = true;
      ProgramArguments = [ (lib.getExe pkgs.dark-mode-notify) "${themeSwitch}" ];
      RunAtLoad = true;
    };
  };

  home.file.".config/ghostty/config".text = ''
    theme = "light:Everforest Light - Soft,dark:Everforest Dark - Medium"

    font-family = "JetBrainsMono Nerd Font Mono"
    font-size = 12
    font-feature = "-calt"
    font-feature = "-clig"
    font-feature = "-liga"

    cursor-style-blink = false
    cursor-invert-fg-bg = true

    shell-integration = fish
  '';

  home.file.".config/yabai/yabairc".source = ./yabairc;
  home.file.".config/yabai/yabairc".executable = true;

  home.file.".config/skhd/skhdrc".source = ./skhdrc;
  home.file.".config/skhd/skhdrc".executable = true;

  home.file.".config/borders/bordersrc".source = ./bordersrc;
  home.file.".config/borders/bordersrc".executable = true;

  home.file.".config/aerospace/aerospace.toml".source = ./aerospace.toml;

  home.file.".config/zed/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/macos-nix-config/home/zed_settings.json";
}
