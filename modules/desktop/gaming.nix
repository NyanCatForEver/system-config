{ pkgs, ... }:

{
  hardware.graphics.enable32Bit = true;

  programs.steam.enable = true;
  programs.gamescope.enable = true;

  environment.systemPackages = with pkgs; [
    epic-games-launcher

    mangohud
    prismlauncher

    boxflat
  ];

  services.udev.packages = with pkgs; [
    boxflat
  ];
}
