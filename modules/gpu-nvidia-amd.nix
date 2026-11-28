{
  config,
  lib,
  pkgs,
  ...
}: {
  ##########################################################################
  # NVIDIA + AMD HYBRID GRAPHICS
  #
  # Notebook:
  #   AMD Ryzen 7 5800H
  #   NVIDIA RTX 3070 Laptop GPU
  #
  # NixOS:
  #   26.11
  #
  # Kernel:
  #   Linux 7.3 series
  #
  # KDE:
  #   Plasma 6.8
  #
  # Režim:
  #   AMD = integrovaná grafika / běžný provoz
  #   NVIDIA = PRIME Render Offload pro náročné aplikace a hry
  #
  ##########################################################################

  ##########################################################################
  # GRAFICKÝ OVLADAČ
  ##########################################################################

  services.xserver.videoDrivers = [
    "nvidia"
  ];

  ##########################################################################
  # ZÁKLADNÍ GRAFICKÁ PODPORA
  ##########################################################################

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  ##########################################################################
  # NVIDIA
  ##########################################################################

  hardware.nvidia = {
    ########################################################################
    # WAYLAND / KDE PLASMA
    ########################################################################

    modesetting.enable = true;

    ########################################################################
    # POWER MANAGEMENT
    ########################################################################

    powerManagement.enable = true;
    powerManagement.finegrained = true;

    ########################################################################
    # PROPRIETÁRNÍ NVIDIA KERNEL MODUL
    #
    # RTX 3070 podporuje také open kernel modules.
    #
    # Zatím ponecháváme proprietární variantu, protože tato konfigurace
    # vychází z posledního funkčního nastavení notebooku.
    ########################################################################

    open = false;

    ########################################################################
    # NVIDIA PRODUCTION DRIVER
    #
    # Ovladač přebíráme přímo z Nixpkgs 26.11.
    #
    # Nepoužíváme ručně připnutou verzi 595.99.02.
    #
    # Výhody:
    #   - ovladač odpovídá zvolené verzi Nixpkgs
    #   - kernel modul se sestavuje pro aktuální boot.kernelPackages
    #   - odpadají ručně spravované SHA256 hashe
    #
    # Používáme production větev namísto beta / new feature.
    ########################################################################

    package =
      config.boot.kernelPackages.nvidiaPackages.production;

    ########################################################################
    # PRIME RENDER OFFLOAD
    #
    # AMD Radeon:
    #   běžná práce a desktop
    #
    # NVIDIA RTX 3070:
    #   hry, renderování a náročné aplikace
    #
    ########################################################################

    prime = {
      offload.enable = true;

      # NixOS automaticky vytvoří příkaz:
      #
      #   nvidia-offload <program>
      #
      offload.enableOffloadCmd = true;

      ######################################################################
      # PCI BUS ID
      #
      # AMD:
      #   PCI:4:0:0
      #
      # NVIDIA:
      #   PCI:1:0:0
      #
      # Ověření:
      #
      #   lspci | grep -E "VGA|3D"
      #
      ######################################################################

      amdgpuBusId = "PCI:4:0:0";

      nvidiaBusId = "PCI:1:0:0";
    };
  };

  ##########################################################################
  # GRAFICKÉ DIAGNOSTICKÉ NÁSTROJE
  ##########################################################################

  environment.systemPackages = with pkgs; [
    # Vulkan diagnostika
    vulkan-tools

    # VA-API diagnostika
    libva-utils
  ];
}
