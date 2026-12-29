{
  inputs = {
    system-config-private.url = "git+https://github.com/NyanCatForEver/system-config-private.git";
    #system-config-private.url = "path:/home/nyan/system-config-private";

    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    nixpkgs-patcher.url = "github:gepbird/nixpkgs-patcher";

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-unstable = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    i915-sriov-dkms = {
      url = "github:strongtz/i915-sriov-dkms?ref=2026.11.26";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs-patcher,
      ...
    }@inputs:
    let
      overlay = {
        nixpkgs.overlays = [
          (
            final: prev:
            let
              system = final.stdenv.hostPlatform.system;
            in
            {
              helium = inputs.helium.packages.${system}.default;
              agenix = inputs.agenix.packages.${system}.default;
            }
          )
        ];
      };

      nixosSystem =
        hostName:
        {
          nixpkgs ? inputs.nixpkgs,
          patches ? _: [ ],
          modules ? [ ],
        }:
        nixpkgs-patcher.lib.nixosSystem {
          modules = modules ++ [
            overlay
            ./common
            ./hosts/${hostName}/configuration.nix
            ./hosts/${hostName}/hardware-configuration.nix
          ];

          specialArgs = {
            inherit hostName;
            modules = category: paths: map (path: ./modules/${category}/${path}) paths;
            private = inputs.system-config-private.private.hosts.${hostName};
          };
          nixpkgsPatcher = { inherit inputs nixpkgs patches; };
        };

      desktopPatches = pkgs: [
        (pkgs.fetchpatch2 {
          name = "dux-*: 2.2.0 -> 2.2.1";
          url = "https://github.com/NixOS/nixpkgs/pull/604588.patch";
          hash = "sha256-eVwXdYeucFXa66HCIYawDiS71gV0bhzPeNcjQt3X2Pc=";
        })
        (pkgs.fetchpatch2 {
          name = "intellij-idea: 2026.3.1 -> 2026.3.2";
          url = "https://github.com/NixOS/nixpkgs/commit/3e46c99cd4b08868d30d00a9cc312c835651d785.patch";
          hash = "sha256-fT0rQJuUlSnZ2tKmq2o2PaXv8wiy9URdazpSnxCndGU=";
        })
        (pkgs.fetchpatch2 {
          name = "notesnook: 3.4.7 -> 3.4.15";
          url = "https://github.com/NixOS/nixpkgs/pull/608457.patch";
          hash = "sha256-GMsH59y/I6X3RLYNcF/gw0VWMHW2cb1HYtZL8QG62W8=";
        })
        (pkgs.fetchpatch2 {
          name = "niri: 26.04 -> 26.12";
          url = "https://github.com/NixOS/nixpkgs/pull/608936.patch";
          hash = "sha256-/Gq++0dIM90ApNHlZ7LVkL4foDorGpqypR8zYhvb3TU=";
        })
      ];

      systems = {
        homenix.modules = [
          inputs.agenix.nixosModules.default
          inputs.i915-sriov-dkms.nixosModules.default
        ];
        nixpad = {
          nixpkgs = inputs.nixpkgs-unstable;
          modules = [ inputs.agenix-unstable.nixosModules.default ];
          patches = desktopPatches;
        };
        nixyan = {
          nixpkgs = inputs.nixpkgs-unstable;
          modules = [ inputs.agenix-unstable.nixosModules.default ];
          patches = desktopPatches;
        };
      };
    in
    {
      nixosConfigurations = builtins.mapAttrs nixosSystem systems;
    };
}
