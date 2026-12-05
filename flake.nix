{
  inputs = {
    # Use `nix flake update` to update the flake to the latest revision of the chosen release channel.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixneovimplugins.url = "github:NixNeovim/NixNeovimPlugins";
    impermanence.url = "github:nix-community/impermanence"; # has no inputs
    nix-flatpak.url = "github:farberbrodsky/nix-flatpak/fix-doc-error";
    optnix = {
      url = "sourcehut:~watersucks/optnix";
      inputs.nixpkgs.follows = "nixpkgs"; # not sure bout this
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs"; # not sure bout this
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      treefmt-nix,
      ...
    }:
    let
      my-utils = import ./utils inputs;
      hosts = import ./hosts;

      # Hosts only get a system/home config if they define one, so a host that is
      # e.g. managed by home-manager on another distro stays a home-only entry.
      nixosHosts = nixpkgs.lib.filterAttrs (_: host: host ? system) hosts;
      homeHosts = nixpkgs.lib.filterAttrs (_: host: host ? home) hosts;

      systems = [
        "aarch64-linux"
        "i686-linux"
        "x86_64-linux"
      ];

      eachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # Eval the treefmt modules from ./treefmt.nix
      treefmtEval = eachSystem (pkgs: treefmt-nix.lib.evalModule pkgs ./treefmt.nix);
    in
    {
      # Your custom packages
      # Accessible through 'nix build', 'nix shell', etc
      packages = eachSystem (pkgs: import ./pkgs pkgs);

      # for `nix fmt`
      formatter = eachSystem (pkgs: treefmtEval.${pkgs.stdenv.hostPlatform.system}.config.build.wrapper);
      # for `nix flake check`
      checks = eachSystem (pkgs: {
        formatting = treefmtEval.${pkgs.stdenv.hostPlatform.system}.config.build.check self;
      });

      # Custom packages and modifications, exported as overlays
      # Each overlay needs to be individually imported in configuration.nix and home.nix
      overlays = import ./overlays { inherit inputs; };

      # Stuff you would upstream into nixpkgs
      nixosModules = import ./modules/nixos;
      # Stuff you would upstream into home-manager
      homeManagerModules = import ./modules/home-manager;

      nixosConfigurations = nixpkgs.lib.mapAttrs (
        _host: hostConfig:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            inherit my-utils;
          };
          modules = [
            (hostConfig.system // { inherit (hostConfig) misha; })
            ./configuration.nix
          ];
        }
      ) nixosHosts;

      homeConfigurations = nixpkgs.lib.mapAttrs' (
        host: hostConfig:
        nixpkgs.lib.nameValuePair "${hostConfig.home.home.username}@${host}" (
          home-manager.lib.homeManagerConfiguration {
            # TODO improve
            pkgs = nixpkgs.legacyPackages.x86_64-linux;

            modules = [
              (hostConfig.home // { inherit (hostConfig) misha; })
              ./home.nix
            ];
            extraSpecialArgs = {
              inherit inputs;
              inherit my-utils;
              hostname = host;
            };
          }
        )
      ) homeHosts;
    };
}
