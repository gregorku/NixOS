{
  config,
  pkgs,
  unstable,
  ...
}: let
  vscodiumDataDir = "${config.home.homeDirectory}/.application-data/vscodium";

  vscodiumUserDataDir = "${vscodiumDataDir}/user-data";
  vscodiumExtensionsDir = "${vscodiumDataDir}/extensions";

  # --------------------------------------------------------
  # Zoo Code
  # --------------------------------------------------------

  zooCode = pkgs.stdenvNoCC.mkDerivation {
    pname = "zoo-code";
    version = "3.82.0";

    src = pkgs.fetchurl {
      url =
        "https://open-vsx.org/api/ZooCodeOrganization/zoo-code/3.82.0/file/"
        + "ZooCodeOrganization.zoo-code-3.82.0.vsix";

      hash = "sha256-68UrCEXwwLu+lAlvpgrtL0V+FjboSG6N0hOVPnUk9S4=";
    };

    nativeBuildInputs = [
      pkgs.unzip
    ];

    dontUnpack = true;

    installPhase = ''
      mkdir -p "$out/share/vscode/extensions/ZooCodeOrganization.zoo-code"

      unzip -q "$src" -d "$TMPDIR/zoo-code"

      cp -r "$TMPDIR/zoo-code/extension/." \
        "$out/share/vscode/extensions/ZooCodeOrganization.zoo-code/"
    '';
  };

  # --------------------------------------------------------
  # PlatformIO IDE
  #
  # PlatformIO IDE 3.3.4
  #
  # PlatformIO IDE používá ms-vscode.cpptools jako
  # extensionDependency, proto instalujeme obě rozšíření.
  # --------------------------------------------------------

  platformioIde = pkgs.stdenvNoCC.mkDerivation {
    pname = "platformio-ide";
    version = "3.3.4";

    src = pkgs.fetchurl {
      url =
        "https://github.com/platformio/platformio-vscode-ide/releases/download/"
        + "v3.3.4/platformio-ide-3.3.4.vsix";

      hash = "sha256-XQ+XW0OgOmg/HYduvfN11Gm8Tp5zThU9nzz7J1R2D0c=";
    };

    nativeBuildInputs = [
      pkgs.unzip
    ];

    dontUnpack = true;

    installPhase = ''
      mkdir -p "$out/share/vscode/extensions/platformio.platformio-ide"

      unzip -q "$src" -d "$TMPDIR/platformio-ide"

      cp -r "$TMPDIR/platformio-ide/extension/." \
        "$out/share/vscode/extensions/platformio.platformio-ide/"

      # Metadata PlatformIO IDE z kořene VSIX
      for file in CHANGELOG.md LICENSE README.md; do
        if [ -f "$TMPDIR/platformio-ide/$file" ]; then
          cp "$TMPDIR/platformio-ide/$file" \
            "$out/share/vscode/extensions/platformio.platformio-ide/"
        fi
      done
    '';
  };

  # --------------------------------------------------------
  # Podpis aktuální sady rozšíření
  #
  # Mění se pouze tehdy, když se skutečně změní obsah
  # některého z derivací níže.
  # --------------------------------------------------------

  vscodiumExtensionsSignature = builtins.hashString "sha256" (
    builtins.concatStringsSep "\n" [
      "${pkgs.vscode-extensions.jnoortheen.nix-ide}"
      "${pkgs.vscode-extensions.kamadorueda.alejandra}"
      "${pkgs.vscode-extensions.ms-ceintl.vscode-language-pack-cs}"
      "${pkgs.vscode-extensions.redhat.vscode-yaml}"
      "${pkgs.vscode-extensions.ms-vscode.cpptools}"
      "${zooCode}"
      "${platformioIde}"
    ]
  );

  # --------------------------------------------------------
  # Manifest rozšíření generovaný přímo v Nixu
  # --------------------------------------------------------

  mkExtensionEntry = {
    id,
    version,
    relativeLocation,
  }: {
    identifier.id = id;
    version = version;

    location = {
      "$mid" = 1;
      path = "${vscodiumExtensionsDir}/${relativeLocation}";
      scheme = "file";
    };

    relativeLocation = relativeLocation;

    metadata = {
      installedTimestamp = 0;
      source = "gallery";
      isPreReleaseVersion = false;
    };
  };

  vscodiumExtensionsManifest = pkgs.writeText "vscodium-extensions.json" (
    builtins.toJSON (
      map mkExtensionEntry [
        {
          id = "jnoortheen.nix-ide";
          version = pkgs.vscode-extensions.jnoortheen.nix-ide.version;
          relativeLocation = "jnoortheen.nix-ide";
        }

        {
          id = "kamadorueda.alejandra";
          version = pkgs.vscode-extensions.kamadorueda.alejandra.version;
          relativeLocation = "kamadorueda.alejandra";
        }

        {
          id = "ms-ceintl.vscode-language-pack-cs";
          version = pkgs.vscode-extensions.ms-ceintl.vscode-language-pack-cs.version;
          relativeLocation = "MS-CEINTL.vscode-language-pack-cs";
        }

        {
          id = "redhat.vscode-yaml";
          version = pkgs.vscode-extensions.redhat.vscode-yaml.version;
          relativeLocation = "redhat.vscode-yaml";
        }

        {
          id = "ms-vscode.cpptools";
          version = pkgs.vscode-extensions.ms-vscode.cpptools.version;
          relativeLocation = "ms-vscode.cpptools";
        }

        {
          id = "zoocodeorganization.zoo-code";
          version = zooCode.version;
          relativeLocation = "ZooCodeOrganization.zoo-code";
        }

        {
          id = "platformio.platformio-ide";
          version = platformioIde.version;
          relativeLocation = "platformio.platformio-ide";
        }
      ]
    )
  );

  # --------------------------------------------------------
  # VSCodium
  # --------------------------------------------------------

  vscodium = pkgs.symlinkJoin {
    name = "vscodium-custom";

    paths = [
      unstable.vscodium-fhs
    ];

    nativeBuildInputs = [
      pkgs.makeWrapper
    ];

    postBuild = ''
      wrapProgram "$out/bin/codium" \
        --add-flags "--user-data-dir=${vscodiumUserDataDir}" \
        --add-flags "--extensions-dir=${vscodiumExtensionsDir}"
    '';
  };
in {
  # --------------------------------------------------------
  # VSCodium + Nix nástroje
  # --------------------------------------------------------

  home.packages = [
    vscodium
    pkgs.nil
    pkgs.alejandra
  ];

  # --------------------------------------------------------
  # Adresáře VSCodiumu
  #
  # ~/.application-data/vscodium/
  # ├── user-data/
  # └── extensions/
  #
  # Celý adresář je součástí zálohy .application-data.
  # --------------------------------------------------------

  home.activation.vscodiumDirectories = config.lib.dag.entryAfter ["linkGeneration"] ''
    mkdir -p "${vscodiumUserDataDir}/User"
    mkdir -p "${vscodiumExtensionsDir}"
  '';

  # --------------------------------------------------------
  # Výchozí settings.json
  #
  # settings.json není spravován přes home.file.
  # Musí zůstat skutečným zapisovatelným souborem.
  # --------------------------------------------------------

  home.activation.vscodiumSettings = config.lib.dag.entryAfter ["vscodiumDirectories"] ''
          SETTINGS="${vscodiumUserDataDir}/User/settings.json"

          # Odstranění případného starého Home Manager symlinku.
          if [ -L "$SETTINGS" ]; then
            rm -f "$SETTINGS"
          fi

          # Výchozí konfiguraci vytvoříme pouze při první instalaci.
          if [ ! -e "$SETTINGS" ]; then
            cat > "$SETTINGS" <<'EOF'
    {
      "editor.insertSpaces": true,
      "editor.tabSize": 2,
      "editor.formatOnSave": true,

      "files.autoSave": "afterDelay",
      "files.autoSaveDelay": 1000,

      "workbench.startupEditor": "none",

      "nix.enableLanguageServer": true,
      "nix.serverPath": "nil",
      "nix.formatterPath": "alejandra",

      "[nix]": {
        "editor.defaultFormatter": "kamadorueda.alejandra",
        "editor.formatOnSave": true,
        "editor.tabSize": 2,
        "editor.insertSpaces": true
      }
    }
    EOF
          fi
  '';

  # --------------------------------------------------------
  # VSCodium extensions
  #
  # Rozšíření jsou kopírována do:
  # ~/.application-data/vscodium/extensions
  #
  # Kontroluje se:
  # - podpis aktuální sady rozšíření
  # - existence jednotlivých adresářů
  # - existence a neprázdnost extensions.json
  #
  # Kopie musí být zapisovatelná, protože VSCodium
  # pracuje s vlastními metadaty rozšíření.
  # --------------------------------------------------------

  home.activation.vscodiumExtensions = config.lib.dag.entryAfter ["vscodiumSettings"] ''
    EXTENSIONS="${vscodiumExtensionsDir}"
    SIGNATURE_FILE="$EXTENSIONS/.nix-signature"
    MANIFEST_FILE="$EXTENSIONS/extensions.json"
    NEW_SIGNATURE="${vscodiumExtensionsSignature}"

    NEEDS_SYNC=false

    # ------------------------------------------------------
    # Kontrola podpisu
    # ------------------------------------------------------

    if [ ! -f "$SIGNATURE_FILE" ] || \
       [ "$(cat "$SIGNATURE_FILE")" != "$NEW_SIGNATURE" ]; then
      NEEDS_SYNC=true
    fi

    # ------------------------------------------------------
    # Kontrola existence všech rozšíření
    # ------------------------------------------------------

    for EXT_DIR in \
      "jnoortheen.nix-ide" \
      "kamadorueda.alejandra" \
      "MS-CEINTL.vscode-language-pack-cs" \
      "redhat.vscode-yaml" \
      "ms-vscode.cpptools" \
      "ZooCodeOrganization.zoo-code" \
      "platformio.platformio-ide"
    do
      if [ ! -d "$EXTENSIONS/$EXT_DIR" ]; then
        NEEDS_SYNC=true
      fi
    done

    # ------------------------------------------------------
    # Kontrola manifestu
    #
    # Pokud chybí nebo je prázdný, musí se znovu vytvořit.
    # ------------------------------------------------------

    if [ ! -s "$MANIFEST_FILE" ]; then
      NEEDS_SYNC=true
    fi

    # ------------------------------------------------------
    # Pokud je vše aktuální, synchronizaci přeskočíme.
    # ------------------------------------------------------

    if [ "$NEEDS_SYNC" = false ]; then
      echo "VSCodium rozšíření beze změny, přeskakuji synchronizaci." >&2
    else

      echo "Synchronizuji VSCodium rozšíření..." >&2

      # ----------------------------------------------------
      # Oprava práv existujících rozšíření
      # ----------------------------------------------------

      if [ -d "$EXTENSIONS" ]; then
        chmod -R u+rwX "$EXTENSIONS"
      fi

      # ----------------------------------------------------
      # Odstranění starých verzí a symlinků
      # ----------------------------------------------------

      rm -rf \
        "$EXTENSIONS/jnoortheen.nix-ide" \
        "$EXTENSIONS/jnoortheen.nix-ide-"* \
        "$EXTENSIONS/kamadorueda.alejandra" \
        "$EXTENSIONS/kamadorueda.alejandra-"* \
        "$EXTENSIONS/MS-CEINTL.vscode-language-pack-cs" \
        "$EXTENSIONS/ms-ceintl.vscode-language-pack-cs-"* \
        "$EXTENSIONS/redhat.vscode-yaml" \
        "$EXTENSIONS/redhat.vscode-yaml-"* \
        "$EXTENSIONS/ms-vscode.cpptools" \
        "$EXTENSIONS/ms-vscode.cpptools-"* \
        "$EXTENSIONS/ZooCodeOrganization.zoo-code" \
        "$EXTENSIONS/zoocodeorganization.zoo-code-"* \
        "$EXTENSIONS/platformio.platformio-ide" \
        "$EXTENSIONS/platformio.platformio-ide-"*

      # ----------------------------------------------------
      # Nix IDE
      # ----------------------------------------------------

      cp -a \
        "${pkgs.vscode-extensions.jnoortheen.nix-ide}/share/vscode/extensions/jnoortheen.nix-ide" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # Alejandra
      # ----------------------------------------------------

      cp -a \
        "${pkgs.vscode-extensions.kamadorueda.alejandra}/share/vscode/extensions/kamadorueda.alejandra" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # Czech Language Pack
      # ----------------------------------------------------

      cp -a \
        "${pkgs.vscode-extensions.ms-ceintl.vscode-language-pack-cs}/share/vscode/extensions/MS-CEINTL.vscode-language-pack-cs" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # Red Hat YAML
      # ----------------------------------------------------

      cp -a \
        "${pkgs.vscode-extensions.redhat.vscode-yaml}/share/vscode/extensions/redhat.vscode-yaml" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # Microsoft C/C++
      #
      # PlatformIO IDE používá toto rozšíření jako
      # extensionDependency.
      # ----------------------------------------------------

      cp -a \
        "${pkgs.vscode-extensions.ms-vscode.cpptools}/share/vscode/extensions/ms-vscode.cpptools" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # Zoo Code
      # ----------------------------------------------------

      cp -a \
        "${zooCode}/share/vscode/extensions/ZooCodeOrganization.zoo-code" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # PlatformIO IDE
      # ----------------------------------------------------

      cp -a \
        "${platformioIde}/share/vscode/extensions/platformio.platformio-ide" \
        "$EXTENSIONS/"

      # ----------------------------------------------------
      # Nastavení práv
      # ----------------------------------------------------

      chmod -R u+rwX "$EXTENSIONS"

      # ----------------------------------------------------
      # Runtime metadata VSCodiumu
      # ----------------------------------------------------

      rm -f "$EXTENSIONS/.obsolete"

      cp -f "${vscodiumExtensionsManifest}" "$MANIFEST_FILE"
      chmod u+rw "$MANIFEST_FILE"

      # ----------------------------------------------------
      # Podpis zapisujeme až po úspěšné synchronizaci.
      # ----------------------------------------------------

      echo "$NEW_SIGNATURE" > "$SIGNATURE_FILE"

      echo "VSCodium rozšíření byla synchronizována." >&2

    fi
  '';
}
