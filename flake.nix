{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    #nixos-rockchip.url = "github:netogallo/nixos-rockchip?ref=feature/opi5b-linux-lts";
    nixos-rockchip.url = "github:nabam/nixos-rockchip";
    flake-parts.url = "github:hercules-ci/flake-parts";
    #nix-crypto.url = "github:netogallo/nix-crypto/main";
    nix-crypto.url = "github:netogallo/nix-crypto";
    nnf.url = "github:thelegy/nixos-nftables-firewall";
    tikal-prelude.url = "github:netogallo/tikal-prelude";
  };

  outputs = inputs@{ self, flake-parts, tikal-prelude, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } ({ withSystem, flake-parts-lib, ... }:
    let
      inherit (flake-parts-lib) importApply;
      flakeModules.default =
        importApply ./flakeModule.nix { inherit withSystem tikal-prelude; tikal-flake = self; };
    in
    {
      imports = [
        flake-parts.flakeModules.flakeModules
        # To import an internal flake module: ./other.nix
        # To import an external flake module:
        #   1. Add foo to inputs
        #   2. Add foo as a parameter to the outputs function
        #   3. Add here: foo.flakeModule
      ];
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      perSystem = { config, self', inputs', pkgs, system, ... }: {
        # Per-system attributes can be defined here. The self' and inputs'
        # module parameters provide easy access to attributes of the same
        # system.

        # Equivalent to  inputs'.nixpkgs.legacyPackages.hello;
      };
      flake =
        flake-parts.lib.mkFlake { inherit inputs; } {
          imports = [
            flakeModules.default
            ./test/flakeModule.nix
          ];
          systems = [ "x86_64-linux"];
          perSystem = { ... }: {};
        flake = {
          inherit flakeModules;
          # The usual flake attributes can be defined here, including system-
          # agnostic ones like nixosModule and system-enumerating ones, although
          # those are more easily expressed in perSystem.
          #flakeModules.default = ./flakeModule.nix;
        };
      };
    })
  ;
}
