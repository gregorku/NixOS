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
    # CLI
    zoxide
    fzf
    eza
    bat
    ripgrep
    fd
    tmux
    lazygit

    # Nix vývoj
    nixd
    nixfmt

    # Media
    jellyfin-media-player

    # Python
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
  # ZSH SHELL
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

      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#pracovniPc";
    };

    initContent = ''
      # TERM při SSH připojení
      if [[ -n "$SSH_CONNECTION" ]]; then
        export TERM=xterm-256color
      fi

      # Zoxide
      eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"

      # FZF
      source <(${pkgs.fzf}/bin/fzf --zsh)
    '';
  };

  # ============================================================
  # STARSHIP PROMPT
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
        style_user = "#a6e3a1";
      };

      hostname = {
        ssh_only = false;
        format = "@$hostname";
        style = "#89b4fa";
      };

      directory = {
        style = "#89b4fa";
        truncation_length = 3;
      };

      git_branch = {
        symbol = "🌱 ";
        style = "#f9e2af";
      };

      git_status = {
        style = "#f38ba8";
      };

      cmd_duration = {
        min_time = 500;
        format = "⏱ $duration ";
        style = "#fab387";
      };

      character = {
        success_symbol = "[➜](#a6e3a1)";
        error_symbol = "[✗](#f38ba8)";
      };
    };
  };
}
