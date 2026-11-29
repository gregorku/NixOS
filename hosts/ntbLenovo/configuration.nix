{
  config,
  pkgs,
  lib,
  unstable,
  ...
}: {
  # ============================================================
  # NIXPKGS / MODULY
  # ============================================================

  _module.args = {
    inherit unstable;
  };

  nixpkgs.config.allowUnfree = true;

  programs.fish.enable = true;
  # Fish – vypnutí generování completions z manuálových stránek
  programs.fish.generateCompletions = false;

  imports = [
    ./hardware-configuration.nix

    # ----------------------------------------------------------
    # ZÁKLADNÍ SYSTÉMOVÉ MODULY
    # ----------------------------------------------------------

    ../../modules/common-users.nix
    ../../modules/common-audio.nix
    ../../modules/common-desktop-kde.nix
    ../../modules/common-securityPc.nix
    ../../modules/common-bluetooth.nix
    ../../modules/common-printing.nix
    ../../modules/common-print-Brother.nix
    ../../modules/common-apps.nix
    ../../modules/common-flatpak.nix
    ../../modules/common-appimage.nix
    ../../modules/common-filesystems.nix
    ../../modules/common-snapshots.nix
    ../../modules/gpu-nvidia-amd.nix

    # ----------------------------------------------------------
    # NOTEBOOK
    # ----------------------------------------------------------

    ../../modules/notebook-power.nix

    # ----------------------------------------------------------
    # SÍŤ / SWAP
    # ----------------------------------------------------------

    ../../modules/common-swap.nix
    ../../modules/common-networkmanager.nix
    ../../modules/common-firewall-ntb.nix

    # ----------------------------------------------------------
    # VIRTUALIZACE / INCUS
    #
    # ZATÍM VYPNUTO.
    #
    # Vrátíme po prvním úspěšném bootu a základní kontrole
    # systému.
    # ----------------------------------------------------------

    # ../../modules/common-virtualization.nix
    ../../modules/common-incus.nix
  ];

  # ============================================================
  # HOSTNAME
  # ============================================================

  networking.hostName = "ntbLenovo";

  # ============================================================
  # AGENIX
  # ============================================================

  age.secrets.aider-openrouter = {
    file = ../../secrets/AI/openrouter-aider.age;
    owner = "gregor";
    group = "users";
    mode = "0400";
  };

  # ============================================================
  # LOKALIZACE / JAZYK
  # ============================================================

  i18n.defaultLocale = "cs_CZ.UTF-8";

  i18n.supportedLocales = [
    "cs_CZ.UTF-8/UTF-8"
    "en_US.UTF-8/UTF-8"
  ];

  time.timeZone = "Europe/Prague";

  console.keyMap = "cz";

  services.xserver.xkb = {
    layout = "cz";
    variant = "";
  };

  # ============================================================
  # DATALINUX – DRUHÝ DISK
  # Samsung 990 EVO 2TB
  # ============================================================

  boot.initrd.luks.devices."data_crypt" = {
    device = "/dev/disk/by-uuid/b56c0b20-f566-44b5-8f81-54bbcd61cf10";
    keyFile = "/root/keys/data.key";
    allowDiscards = true;
  };

  boot.initrd.secrets = {
    "/root/keys/data.key" = /root/keys/data.key;
  };

  fileSystems."/run/media/gregor/DataLinux" = {
    device = "/dev/mapper/data_crypt";
    fsType = "btrfs";

    options = [
      "compress=zstd"
      "noatime"
      "nofail"
      "commit=120"
    ];
  };

  # ============================================================
  # AGENIX – PROMĚNNÉ PRO KLÍČE
  # ============================================================

  environment.sessionVariables = {
    AGENIX_AGE_KEY_FILE = "/home/gregor/.application-data/agenix/keys.txt";

    AGE_KEY_FILE = "/home/gregor/.application-data/agenix/keys.txt";
  };

  # ============================================================
  # LEGION 5 – AMD AUDIO FIX
  # ============================================================

  hardware.firmware = [
    pkgs.sof-firmware
  ];

  boot.blacklistedKernelModules = [
    "snd_pci_acp5x"
    "snd_rn_pci_acp3x"
  ];

  boot.kernelModules = [
    "snd_hda_intel"
  ];

  boot.kernelParams = [
    "snd_hda_intel.dmic_detect=0"
  ];

  # ============================================================
  # NIX OPTIMALIZACE
  # ============================================================

  nix.settings = {
    auto-optimise-store = true;

    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 15d";
  };

  # ============================================================
  # ETHERNET – VYPNUTÍ EEE PRO REALTEK eno1
  # ============================================================

  systemd.services.disable-eee-eno1 = {
    description = "Disable EEE on eno1";

    after = [
      "sys-subsystem-net-devices-eno1.device"
      "network-pre.target"
    ];

    wants = [
      "sys-subsystem-net-devices-eno1.device"
    ];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.ethtool}/bin/ethtool --set-eee eno1 eee off";
      RemainAfterExit = "yes";
    };

    wantedBy = ["multi-user.target"];
  };

  # ============================================================
  # KERNEL
  #
  # NixOS 26.11
  #
  # Linux 7.3 series
  #
  # Cílová verze: 7.3.6
  #
  # Přesnou verzi ověříme pomocí nix eval před sestavením.
  # ============================================================

  boot.kernelPackages = pkgs.linuxPackages_7_3;

  # ============================================================
  # INPUT
  # ============================================================

  services.libinput.enable = true;

  # ============================================================
  # SYSTEMD-BOOT
  # ============================================================

  boot.loader.systemd-boot.enable = true;

  boot.loader.systemd-boot.configurationLimit = 5;

  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.efi.efiSysMountPoint = "/boot/efi";

  # ============================================================
  # ODEZVA SYSTÉMU PŘI VELKÉM ZÁPISU
  # ============================================================

  boot.kernel.sysctl = {
    "vm.dirty_background_ratio" = 3;
    "vm.dirty_ratio" = 6;
    "vm.dirty_expire_centisecs" = 3000;
    "vm.dirty_writeback_centisecs" = 500;
  };

  # ============================================================
  # NIXOS STATE VERSION
  #
  # NEMĚNIT.
  #
  # Jde o původní verzi instalace.
  # ============================================================

  system.stateVersion = "26.05";
}
