
{
  description = "NixOS configuration for multiple devices";

  inputs = {
    # ============================================================
    # NIXOS 26.05 – STABLE PRO SERVERS AND OTHER HOSTS
    # ============================================================

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # ============================================================
    # NIXOS 26.11 – LENOVO
    # ============================================================

    nixpkgs-26-11.url = "github:NixOS/nixpkgs/nixos-26.11";

    # ============================================================
    # UNSTABLE – SELECTED APPLICATIONS
    # ============================================================

    nixpkgs-unstable.url =
      "github:NixOS/nixpkgs/nixos-unstable";

    # ============================================================
    # HOME MANAGER 26.05 – STABLE
    # ============================================================

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ============================================================
    # HOME MANAGER 26.11 – LENOVO
    # ============================================================

    #home-manager-26-11 = {
    #  url = "github:nix-community/home-manager/release-26.11";
    #  inputs.nixpkgs.follows = "nixpkgs-26-11";
    #};

    # ============================================================
    # OTHER INPUTS
    # ============================================================

    nix-flatpak.url = "github:gmodena/nix-flatpak";

    agenix.url = "github:ryantm/agenix";
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-26-11,
    nixpkgs-unstable,
    home-manager,
    home-manager-26-11,
    nix-flatpak,
    agenix,
    ...
  } @ inputs:

  let
    system = "x86_64-linux";

    # ==========================================================
    # UNSTABLE PACKAGES
    #
    # Shared application source for all hosts.
    # ==========================================================

    unstable = import nixpkgs-unstable {
      inherit system;

      config.allowUnfree = true;
    };

    # ==========================================================
    # HOST CREATION
    #
    # Each host receives:
    #   - Its own Nixpkgs version
    #   - Matching Home Manager
    #   - Shared unstable packages
    # ==========================================================

    mkHost =
      host: homeFile: nixpkgsInput: homeManagerInput:

      let
        # Stable packages matching this host's Nixpkgs.
        stable = import nixpkgsInput {
          inherit system;

          config.allowUnfree = true;
        };
      in

      nixpkgsInput.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit inputs stable unstable;
        };

        modules = [
          ./hosts/${host}/configuration.nix

          # ----------------------------------------------------
          # HOME MANAGER
          # ----------------------------------------------------

          homeManagerInput.nixosModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.extraSpecialArgs = {
              inherit stable unstable;
            };

            home-manager.users.gregor =
              import homeFile;
          }

          # ----------------------------------------------------
          # AGENIX
          # ----------------------------------------------------

          agenix.nixosModules.default
        ];
      };

  in {

    # ============================================================
    # NIXOS HOSTS
    # ============================================================

    nixosConfigurations = {

      # ----------------------------------------------------------
      # NOTEBOOKS
      # ----------------------------------------------------------

      # Lenovo – NixOS 26.11
      ntbLenovo =
        mkHost
          "ntbLenovo"
          ./home/ntbLenovo.nix
          nixpkgs-26-11
          home-manager-26-11;

      # Dell – remains on 26.05 for now
      ntbDell =
        mkHost
          "ntbDell"
          ./home/ntbDell.nix
          nixpkgs
          home-manager;

      # ----------------------------------------------------------
      # WORKSTATIONS
      # ----------------------------------------------------------

      pracovniPc =
        mkHost
          "pracovniPc"
          ./home/pracovniPc.nix
          nixpkgs
          home-manager;

      # ----------------------------------------------------------
      # SERVERS – NIXOS 26.05
      # ----------------------------------------------------------

      domaPcServer =
        mkHost
          "domaPcServer"
          ./home/server.nix
          nixpkgs
          home-manager;

      virtServerPrace =
        mkHost
          "virtServerPrace"
          ./home/server.nix
          nixpkgs
          home-manager;

      pracePcServer =
        mkHost
          "pracePcServer"
          ./home/server.nix
          nixpkgs
          home-manager;

      netcupVPSServer =
        mkHost
          "netcupVPSServer"
          ./home/server.nix
          nixpkgs
          home-manager;

      bratrmachServer =
        mkHost
          "bratrmachServer"
          ./home/server.nix
          nixpkgs
          home-manager;

      testVPSServer =
        mkHost
          "testVPSServer"
          ./home/server.nix
          nixpkgs
          home-manager;

      test =
        mkHost
          "test"
          ./home/server.nix
          nixpkgs
          home-manager;

      testServer =
        mkHost
          "testServer"
          ./home/server.nix
          nixpkgs
          home-manager;

      testServerPrace =
        mkHost
          "testServerPrace"
          ./home/server.nix
          nixpkgs
          home-manager;
    };
  };
}
