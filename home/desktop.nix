{
  config,
  pkgs,
  unstable,
  ...
}: {
  imports = [
    ./common.nix
    #./modules/application-data.nix

    # Aplikace
    ./applications/jellyfin
    ./applications/aider
    ./applications/vscodium
    ./applications/jan
    ./applications/cursor
    ./applications/antigravity
  ];

  # Brave Browser z nixpkgs-unstable
  #home.packages = [
  #  unstable.brave
  #];

  programs.librewolf = {
    enable = true;
    languagePacks = ["cs"];
    settings = {
      "intl.locale.requested" = "cs";
      "intl.multilingual.enabled" = false;
      "privacy.resistFingerprinting.spoofLocale" = false;

      # Firefox Standard místo Strict
      "browser.contentblocking.category" = "standard";
    };
  };

  programs.firefox = {
    enable = true;

    profiles.default = {
      isDefault = true;

      settings = {
        # Obnoví předchozí relaci
        "browser.startup.page" = 3;

        # Nemazat historii ani relaci při ukončení
        "privacy.sanitize.sanitizeOnShutdown" = false;
        "privacy.clearOnShutdown.history" = false;
        "privacy.clearOnShutdown.sessions" = false;
      };
    };
  };
}
