{
  config,
  pkgs,
  unstable,
  stable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    # ======================
    # 📦 SYSTÉM / ZÁKLAD
    # ======================
    git
    nvd
    #unstable.code-cursor
    #unstable.codex
    nano
    mc
    btop
    duf
    fastfetch
    usbutils
    pciutils # 👈 lspci (hardware debug)
    alsa-utils # 👈 aplay, amixer (audio debug)
    system-config-printer
    shellcheck

    #aider-chat

    # ======================
    # 📁 SOUBORY / DISK
    # ======================
    sshfs
    gocryptfs
    krusader
    kdiff3
    meld
    gnome-disk-utility

    # ======================
    # 📁 SOUBORY / decompression
    #
    unzip
    zip
    p7zip
    unrar
    xz
    gzip

    # ======================
    # 🖥️ DESKTOP / UI
    # ======================
    kitty
    gnome-calendar
    crystal-dock

    # ======================
    # 🔐 BEZPEČNOST
    # ======================
    keepassxc

    # ======================
    # 🌐 INTERNET / PROHLÍŽEČE
    # ======================
    vivaldi
    firefox

    # ======================
    # 🌐 SÍŤ / REMOTE
    # ======================
    filezilla
    putty
    remmina
    kdePackages.krdc
    freerdp
    openconnect
    vpn-slice
    nmap
    netdata

    # ======================
    # ☁️ CLOUD / SYNC
    # ======================
    nextcloud-client

    # ======================
    # 📥 STAHOVÁNÍ
    # ======================
    kdePackages.ktorrent

    # ======================
    # 🎬 MULTIMÉDIA / GRAFIKA
    # ======================
    (import (builtins.fetchTarball {
        url = "https://github.com/NixOS/nixpkgs/archive/nixos-26.05.tar.gz";
      }) {
        system = pkgs.stdenv.hostPlatform.system;
      }).vlc
    stable.haruna
    #xnviewmp
    krita
    gimp
    easytag
    puddletag
    #unstable.freecad

    # ======================
    # 📨 KANCELÁŘ
    # ======================
    #libreoffice-qt6-fresh
    unstable.libreoffice-qt
    onlyoffice-desktopeditors
    evolution
    pdfarranger
    unstable.portfolio

    # ======================
    # 🧑‍💻 EDITORY
    # ======================
    kdePackages.kate

    # ======================
    # 📄 PROHLÍŽEČE DOKUMENTŮ
    # ======================
    kdePackages.okular

    # ======================
    # 🗄️ DATABASE
    # ======================
    dbeaver-bin
    mqtt-explorer

    # ======================
    # 🌍 JAZYKY / DICTIONARIES
    # ======================
    hunspell
    hunspellDicts.cs_CZ
    hyphenDicts.cs_CZ
  ];

  # ======================
  # 🌐 LIBREWOLF — deklarativně přes home-manager
  # ======================
  # Tento blok patří do home-manager konfigurace (home.nix), ne sem.
  # programs.librewolf = {
  #   enable = true;
  #   settings = {
  #     "intl.locale.requested"                    = "cs";
  #     "privacy.resistFingerprinting.spoofLocale" = false;
  #   };
  # };

  # ======================
  # 🔤 FONTY
  # ======================
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    corefonts
    carlito
    caladea
  ];

  fonts.fontconfig.defaultFonts = {
    serif = [
      "Liberation Serif"
      "Carlito"
    ];
    sansSerif = [
      "Carlito"
      "Liberation Sans"
    ];
    monospace = ["FiraCode Nerd Font"];
  };
}
