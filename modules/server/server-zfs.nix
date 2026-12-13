{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.server.zfs;
in {
  # ----------------------
  # Volby modulu
  # ----------------------
  options.server.zfs.arcMaxGiB = lib.mkOption {
    type = lib.types.nullOr lib.types.ints.positive;
    default = null;
    example = 10;
    description = ''
      Maximální velikost ZFS ARC v GiB.
      null = bez omezení (ZFS výchozí, téměř celá RAM).
    '';
  };

  config = {
    # ----------------------
    # ZFS podpora
    # ----------------------
    boot.supportedFilesystems = ["zfs"];

    # CLI nástroje
    environment.systemPackages = with pkgs; [
      zfs
    ];

    # ----------------------
    # ZFS služby
    # ----------------------

    # kontrola integrity (scrub)
    services.zfs.autoScrub = {
      enable = true;
      interval = "monthly";
    };

    # TRIM pro SSD
    services.zfs.trim = {
      enable = true;
      interval = "weekly";
    };

    # snapshoty
    services.zfs.autoSnapshot = {
      enable = true;

      frequent = 4; # ~ každých 15 min
      hourly = 24;
      daily = 7;
      weekly = 4;
      monthly = 3;
    };

    # ----------------------
    # Omezení ZFS ARC (per-host přes server.zfs.arcMaxGiB)
    # ----------------------
    boot.extraModprobeConfig = lib.mkIf (cfg.arcMaxGiB != null) ''
      options zfs zfs_arc_max=${toString (cfg.arcMaxGiB * 1024 * 1024 * 1024)}
    '';

    # ----------------------
    # Doporučené systémové nastavení
    # ----------------------

    # ZFS cache (ARC) se stará o paměť lépe než swap-heavy systémy
    boot.kernel.sysctl."vm.swappiness" = 10;

    # ----------------------
    # Bezpečné defaulty (doporučeno)
    # ----------------------

    # automatický import poolů při bootu
    boot.zfs.forceImportRoot = false;
  };
}
