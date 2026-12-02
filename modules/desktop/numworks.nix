{ pkgs, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      nwlink = final.callPackage ../../packages/nwlink/package.nix { };
    })
  ];

  environment.systemPackages = with pkgs; [
    dfu-util
    openocd
    nwlink
  ];

  services.udev.packages = with pkgs; [
    numworks-udev-rules
    openocd
  ];

  users.groups.plugdev = { };
  users.users.nyan.extraGroups = [
    "dialout"
    "plugdev"
  ];
}
