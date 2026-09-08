{
  pkgs,
  config,
  ...
}: {
  home.shell.enableFishIntegration = true;

  home.sessionVariables = {
    SHELL = "${pkgs.fish}/bin/fish";
  };

  catppuccin = {
    enable = true;
    autoEnable = false;
    flavor = "mocha";
  };

  programs.atuin.enable = false;

  programs.fish = {
    enable = true;
    plugins = [
      {
        name = "plugin-git";
        src = pkgs.fishPlugins.plugin-git.src;
      }
      {
        name = "fzf.fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "gruvbox";
        src = pkgs.fishPlugins.gruvbox.src;
      }
      {
        name = "bass";
        src = pkgs.fishPlugins.bass.src;
      }
      {
        name = "foreign-env";
        src = pkgs.fishPlugins.foreign-env.src;
      }
      {
        name = "async-prompt";
        src = pkgs.fishPlugins.async-prompt.src;
      }
      # {
      #   name = "hydro";
      #   src = pkgs.fishPlugins.hydro.src;
      # }
      # {
      #   name = "tide";
      #   src = pkgs.fishPlugins.tide.src;
      # }
      {
        name = "pure";
        src = pkgs.fishPlugins.pure.src;
      }
    ];
    shellInit = ''
      set fish_greeting
      set fish_cursor_default block

      # fish_config prompt choose "informative_vcs"

      # fish_config prompt choose "scales"


      fish_add_path /opt/homebrew/bin
      fish_add_path ~/.local/bin
      # ponytail: macOS session $USER resolves to the corporate SSO identity (dor@noma.security),
      # not the local short name, so nix-darwin's $USER-based per-user PATH entry is wrong.
      # Use the build-time home.username instead of the runtime (broken) $USER.
      fish_add_path --prepend /etc/profiles/per-user/${config.home.username}/bin

      fish_add_path ~/.bun/bin

      #source ${pkgs.asdf-vm}/share/asdf-vm/asdf.fish
      #${pkgs.direnv}/bin/direnv hook fish | source

      if test -d (brew --prefix)"/share/fish/completions"
          set -p fish_complete_path (brew --prefix)/share/fish/completions
      end

      if test -d (brew --prefix)"/share/fish/vendor_completions.d"
          set -p fish_complete_path (brew --prefix)/share/fish/vendor_completions.d
      end

      $HOME/.local/bin/mise activate fish | source


      # Pure
      set -g async_prompt_functions _pure_prompt_git
      set --universal pure_check_for_new_release false
      set --universal pure_shorten_prompt_current_directory_length 1
      set --universal pure_begin_prompt_with_current_directory false
      set --universal pure_enable_single_line_prompt true
      set --universal pure_show_subsecond_command_duration true

      #fish_config theme choose "fish default"
      
      #fish_config theme choose "nord"

      #fish_config theme choose "ayu Dark"

      # set -g fish_color_autosuggestion '555'  'brblack'
      # set -g fish_color_cancel -r
      # set -g fish_color_command --bold
      # set -g fish_color_comment red
      # set -g fish_color_cwd green
      # set -g fish_color_cwd_root red
      # set -g fish_color_end brmagenta
      # set -g fish_color_error brred
      # set -g fish_color_escape 'bryellow'  '--bold'
      # set -g fish_color_history_current --bold
      # set -g fish_color_host normal
      # set -g fish_color_match --background=brblue
      # set -g fish_color_normal normal
      # set -g fish_color_operator bryellow
      # set -g fish_color_param cyan
      # set -g fish_color_quote yellow
      # set -g fish_color_redirection brblue
      # set -g fish_color_search_match 'bryellow'  '--background=brblack'
      # set -g fish_color_selection 'white'  '--bold'  '--background=brblack'
      # set -g fish_color_user brgreen
      # set -g fish_color_valid_path --underline
    '';
    functions.theme_everforest = ''
      set -l mode $argv[1]
      set -l fg red orange yellow green aqua blue purple grey grey_light background background_alt selection search
      if test "$mode" != light; and test "$mode" != dark
        set mode light
        if defaults read -g AppleInterfaceStyle 2>/dev/null | grep -q Dark
          set mode dark
        end
      end

      if test "$mode" = dark
        set fg d3c6aa; set red e67e80; set orange e69875; set yellow dbbc7f
        set green a7c080; set aqua 83c092; set blue 7fbbb3; set purple d699b6
        set grey 7a8478; set grey_light 859289; set background 2d353b
        set background_alt 343f44; set selection 543a48; set search 4d4c43
      else
        set fg 5c6a72; set red f85552; set orange f57d26; set yellow dfa000
        set green 8da101; set aqua 35a77c; set blue 3a94c5; set purple df69ba
        set grey a6b0a0; set grey_light 939f91; set background f3ead3
        set background_alt eae4ca; set selection e1e4bd; set search f1e4c5
      end

      set -g fish_color_normal $fg; set -g fish_color_command $green
      set -g fish_color_builtin $blue; set -g fish_color_function $aqua; set -g fish_color_keyword $red
      set -g fish_color_quote $yellow; set -g fish_color_redirection $aqua; set -g fish_color_end $orange
      set -g fish_color_error $red; set -g fish_color_param $fg; set -g fish_color_option $blue
      set -g fish_color_comment $grey; set -g fish_color_selection $fg --background=$selection
      set -g fish_color_operator $aqua; set -g fish_color_escape $orange; set -g fish_color_autosuggestion $grey
      set -g fish_color_cancel $red --reverse; set -g fish_color_search_match $fg --background=$search
      set -g fish_color_history_current --bold; set -g fish_color_valid_path --underline
      set -g fish_color_cwd $aqua; set -g fish_color_cwd_root $red; set -g fish_color_user $green
      set -g fish_color_host $blue; set -g fish_color_host_remote $purple; set -g fish_color_status $red
      set -g fish_pager_color_progress $grey_light --background=$background_alt
      set -g fish_pager_color_background --background=$background; set -g fish_pager_color_prefix $aqua
      set -g fish_pager_color_completion $fg; set -g fish_pager_color_description $grey
      set -g fish_pager_color_secondary_background --background=$background_alt
      set -g fish_pager_color_secondary_prefix $aqua; set -g fish_pager_color_secondary_completion $fg
      set -g fish_pager_color_secondary_description $grey_light; set -g fish_pager_color_selected_background --background=$selection
      set -g fish_pager_color_selected_prefix $yellow; set -g fish_pager_color_selected_completion $fg
      set -g fish_pager_color_selected_description $grey_light
    '';
    interactiveShellInit = ''
      function __theme_everforest_sync --on-variable fish_theme_mode
        theme_everforest $fish_theme_mode
      end
      theme_everforest
    '';
    shellAliases = {
      vim = "nvim";
      k = "kubectl";
      zellij = "zellij-adaptive";
    };
  };
  programs.starship = {
    enable = false;
    settings = {
      add_newline = false;
      line_break.disabled = false;
      package.disabled = true;
      docker_context.disabled = true;

      format = "$username$hostname$directory$git_branch$git_state$git_status$cmd_duration$python$character";

      time = {
        disabled = true;
      };

      # Catppuccin_mocha
      #palette = "catppuccin_mocha";

      git_branch = {
        format = "[$branch]($style)";
        style = "mauve";
      };

      directory = {
        #truncation_length = 4;
        #style = "bold lavender";
        fish_style_pwd_dir_length = 1;
        style = "blue";
      };

      battery = {
        full_symbol = "• ";
        charging_symbol = "⇡ ";
        discharging_symbol = "⇣ ";
        unknown_symbol = "❓ ";
        empty_symbol = "❗ ";
      };

      nodejs = {
        symbol = "[⬢](bold green) ";
      };

      #character = {
      #  success_symbol = "[❯](green)";
      #  error_symbol = "[❯](red)";
      #  vimcmd_symbol = "[❮](subtext1)";
      #};
      character = {
        success_symbol = "[$exit\\$](green)";
        error_symbol = "[$exit\\$](red)";
        vimcmd_symbol = "[$exit\\❮](subtext1)";
      };
    };
  };
}
