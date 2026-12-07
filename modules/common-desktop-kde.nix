{
  config,
  pkgs,
  lib,
  ...
}: {
  # ----------------------
  # 🖥️ Display manager
  # ----------------------
  services.displayManager.sddm = {
    enable = true;

    # Wayland login screen
    wayland.enable = true;
  };

  # ----------------------
  # 🖥️ KDE Plasma 6
  # ----------------------
  services.desktopManager.plasma6.enable = true;

  # ----------------------
  # 🔗 XDG Portal
  # ----------------------
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;

    # plasma6 modul si sám přidává i GTK portál, ten tu nechceme
    extraPortals = lib.mkForce [
      pkgs.kdePackages.xdg-desktop-portal-kde
    ];
  };

  # ----------------------
  # 🎮 OpenGL / Vulkan
  # ----------------------
  hardware.graphics.enable = true;

  # ----------------------
  # ⚙️ GNOME nastavení pro GTK aplikace
  # ----------------------
  programs.dconf.enable = true;

  # ----------------------
  # 📦 KDE balíčky
  # ----------------------
  environment.systemPackages = with pkgs; [
    # KDE Partition Manager
    kdePackages.partitionmanager

    # KDE Connect
    kdePackages.kdeconnect-kde
    kdePackages.kdialog
    # KDE Správa hesel
    kdePackages.kwalletmanager

    #vyhledávání souborů
    kdePackages.kfind

    # Samba, MTP, archivy...
    kdePackages.kio-extras
    kdePackages.kio-fuse

    #Mikrotik
    pkgs.winbox

    # 🎨 Theme
    catppuccin-kde
    papirus-icon-theme

    # Telefony
    android-tools

    # esp32
    gparted
    picocom
  ];

  # ----------------------
  # 🔐 Sudo
  # ----------------------
  security.sudo.extraRules = [
    {
      users = ["gregor"];
      commands = [
        {
          command = "/run/current-system/sw/bin/openconnect";
          options = ["NOPASSWD"];
        }
        {
          command = "/run/current-system/sw/bin/pkill";
          options = ["NOPASSWD"];
        }
        {
          command = "/run/current-system/sw/bin/wg-quick";
          options = ["NOPASSWD"];
        }
      ];
    }
  ];
}
