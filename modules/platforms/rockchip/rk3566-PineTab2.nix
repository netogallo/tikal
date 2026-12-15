{
  tikal-platforms,
  lib,
  config,
  ...
}:
let
  inherit (tikal-platforms.rockchip) rk3566-PineTab2;
  inherit (lib) mkOption mkIf types;
  inherit (config.tikal.platforms.rockchip.rk3566-PineTab2) enable;
in
  {
    options = {
      tikal.platforms.rockchip.rk3566-PineTab2.enable = mkOption {
        description = "Enable the configuration for the PineTab2 SBC";
        type = types.bool;
        default = false;
      };
    };
    config = mkIf enable {
      nixpkgs.hostPlatform = rk3566-PineTab2.system;
      boot.kernelPackages = rk3566-PineTab2.kernel;
      hardware = {
        inherit (rk3566-PineTab2) firmware;
        deviceTree = rk3566-PineTab2.device-tree;
      };

      # Non-Free Needed for firmware
      nixpkgs.config.allowUnfree = true;

      boot.loader = {
        generic-extlinux-compatible.enable = true;
        grub.enable = false;
      };

      # ZFS must be disabled for arm systems
      nixpkgs.overlays = [
        (final: super: {
          zfs = super.zfs.overrideAttrs (_: {
            meta.platforms = [ ];
          });
        })
      ];
    };
  }
