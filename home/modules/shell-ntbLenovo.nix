{
  config,
  pkgs,
  lib,
  ...
}: {
  # ============================================================
  # UŽIVATELSKÉ BALÍČKY
  # ============================================================

  home.packages = with pkgs; [
    # ----------------------------------------------------------
    # CLI
    # ----------------------------------------------------------

    zoxide
    fzf
    eza
    bat
    ripgrep
    fd
    tmux
    lazygit

    # ----------------------------------------------------------
    # Nix vývoj
    # ----------------------------------------------------------

    nixd
    nixfmt

    # ----------------------------------------------------------
    # Python
    # ----------------------------------------------------------

    (python3.withPackages (
      ps:
        with ps; [
          pandas
          openpyxl
        ]
    ))
  ];

  # ============================================================
  # PROSTŘEDÍ
  # ============================================================

  home.sessionVariables = {
    EDITOR = "nano";
    SAL_USE_VCLPLUGIN = "kf6";
  };

  # ============================================================
  # ZSH
  # ============================================================

  programs.zsh = {
    enable = true;

    enableCompletion = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ll = "eza -lah";
      cat = "bat";
      cd = "z";

      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#ntbLenovo";
    };

    initContent = ''
      # --------------------------------------------------------
      # CURSOR
      # --------------------------------------------------------

      if [[ -f "$HOME/.application-data/cursor/bin/env" ]]; then
        . "$HOME/.application-data/cursor/bin/env"
      fi

      # --------------------------------------------------------
      # SSH TERMINÁL
      # --------------------------------------------------------

      if [[ -n "$SSH_CONNECTION" ]]; then
        export TERM=xterm-256color
      fi

      # --------------------------------------------------------
      # ZOXIDE
      # --------------------------------------------------------

      eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"

      # --------------------------------------------------------
      # FZF
      # --------------------------------------------------------

      source <(${pkgs.fzf}/bin/fzf --zsh)
    '';
  };

  # ============================================================
  # STARSHIP
  # ============================================================

  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      add_newline = false;

      format = "$username$hostname $directory $git_branch $git_status $cmd_duration $character";

      username = {
        show_always = true;
        format = "$user";
        style_user = "#88C0D0";
      };

      hostname = {
        ssh_only = false;
        format = "@$hostname";
        style = "#81A1C1";
      };

      directory = {
        style = "#81A1C1";
        truncation_length = 3;
      };

      git_branch = {
        symbol = "🌱 ";
        style = "#EBCB8B";
      };

      git_status = {
        style = "#BF616A";
      };

      cmd_duration = {
        min_time = 500;
        format = "⏱ $duration ";
        style = "#D08770";
      };

      character = {
        success_symbol = "[➜](#A3BE8C)";
        error_symbol = "[✗](#BF616A)";
      };
    };
  };
}
