{
  config,
  pkgs,
  unstable,
  ...
}: let
  antigravityDataDir = "${config.home.homeDirectory}/.application-data/antigravity-ide";

  antigravityUserDataDir = "${antigravityDataDir}/user-data";
  antigravityExtensionsDir = "${antigravityDataDir}/extensions";
  antigravityConfigDir = "${antigravityDataDir}/config";
  antigravityDataHome = "${antigravityDataDir}/data";
  antigravityCacheDir = "${antigravityDataDir}/cache";

  antigravityIde = pkgs.symlinkJoin {
    name = "antigravity-ide-custom";

    paths = [
      unstable.antigravity-ide-fhs
    ];

    nativeBuildInputs = [
      pkgs.makeWrapper
    ];

    postBuild = ''
      wrapProgram "$out/bin/antigravity-ide" \
        --add-flags "--user-data-dir=${antigravityUserDataDir}" \
        --add-flags "--extensions-dir=${antigravityExtensionsDir}" \
        --set XDG_CONFIG_HOME "${antigravityConfigDir}" \
        --set XDG_DATA_HOME "${antigravityDataHome}" \
        --set XDG_CACHE_HOME "${antigravityCacheDir}"
    '';
  };
in {
  home.packages = [
    antigravityIde
  ];

  home.activation.antigravityIdeDirectories = config.lib.dag.entryAfter ["writeBoundary"] ''
    mkdir -p \
      "${antigravityUserDataDir}" \
      "${antigravityExtensionsDir}" \
      "${antigravityConfigDir}" \
      "${antigravityDataHome}" \
      "${antigravityCacheDir}"
  '';
}
