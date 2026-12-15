{
  tikal-platforms,
  lib,
  config,
  nixos-rockchip,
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

      # The bes2600 kernel module provides wireless connectivity for the PineTab2.
      # The corresponding firmware is already shipped via "hardware.firmware"
      # (see lib/modules/nixos/tikal-platforms/rockchip.nix), so only the
      # out-of-tree kernel module needs to be added here. The module is built
      # against the configured PineTab2 kernel using the package definition
      # provided by the nixos-rockchip flake input.
      #
      # Note: the full "nixos-rockchip.nixosModules.bes2600" module cannot simply
      # be imported here, because "imports" is a top-level module key (it cannot
      # be guarded by "mkIf enable") and this platform module is unconditionally
      # imported into every tikal system via platforms.nix. Importing it
      # unconditionally would force the bes2600 module to be built against the
      # kernel of every system (including non-PineTab2 ones), breaking those
      # builds. Inlining the kernel-module config keeps it conditional.
      boot.extraModulePackages = [
        (config.boot.kernelPackages.callPackage
          "${nixos-rockchip}/pkgs/bes2600-kernel-module.nix"
          { })
      ];
      boot.kernelModules = [ "bes2600" ];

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
