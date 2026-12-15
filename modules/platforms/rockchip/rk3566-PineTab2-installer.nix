{
  config,
  pkgs,
  tikal-rockchip,
  tikal-platforms,
  ...
}:
let
  inherit (tikal-platforms.rockchip) rk3566-PineTab2;
  bootloader-installer = tikal-rockchip.uboot-installer {
    uboot-image = "${rk3566-PineTab2.uboot}/u-boot-rockchip.bin";
  };
in
{
  imports = [
    ./shared.nix
    ./rk3566-PineTab2.nix
  ];
  config = {
    rockchip.uBoot = rk3566-PineTab2.uboot;
    tikal.platforms.rockchip.rk3566-PineTab2.enable = true;
    tikal.installer = {
      platform-name = "rk3566-PineTab2";
      platform-system = rk3566-PineTab2.system;
      platform-config = "{ tikal.platforms.rockchip.rk3566-PineTab2.enable = true; }";
      default-root-device = "/dev/mmcblk0";
      default-boot-device = "/dev/mmcblk0";
      inherit bootloader-installer;
    };
  };
}
