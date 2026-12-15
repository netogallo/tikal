{ nixos-rockchip, build-system, ... }:
let
  # Rockchip devices are ARM only
  system = "aarch64-linux";
  inherit (nixos-rockchip.packages.${system}) brcm43752;
  inherit (nixos-rockchip.packages.${system}) bes2600Firmware uBootPineTab2;

  # Nixos rockchip always builds kernels targeting aarch64. Different
  # system results in cross-compilation.
  inherit (nixos-rockchip.legacyPackages.${build-system}) kernel_linux_6_18_orangepi5b_stable;
  inherit (nixos-rockchip.legacyPackages.${build-system}) kernel_linux_6_18_pinetab_stable;
  inherit (nixos-rockchip.nixosModules) dtOrangePi5B dtOverlayPineTab2 sdImageRockchipInstaller;
  inherit (nixos-rockchip.packages.${system}) uBootOrangePi5B;
in
  {
    rk3588s-OrangePi5B = {
      system = "aarch64-linux";
      kernel = kernel_linux_6_18_orangepi5b_stable;
      firmware = [ brcm43752 ];
      device-tree = (dtOrangePi5B {}).hardware.deviceTree;
      uboot = uBootOrangePi5B;
      sd-image-module = "${nixos-rockchip}/modules/sd-card/sd-image-rockchip-installer.nix";
    };
    rk3566-PineTab2 = {
      system = "aarch64-linux";
      kernel = kernel_linux_6_18_pinetab_stable;
      firmware = [ bes2600Firmware ];
      device-tree = (dtOverlayPineTab2 {
        config = { };
        pkgs = { };
        lib = { };
        modulesPath = "";
      }).hardware.deviceTree // {
        enable = true;
        filter = "rk3566-pinetab2-v2.0.dtb";
      };
      uboot = uBootPineTab2;
      sd-image-module = "${nixos-rockchip}/modules/sd-card/sd-image-rockchip-installer.nix";
    };
  }
