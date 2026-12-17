{
  pkgs,
  config,
  modules,
  ...
}:

{
  imports =
    modules "common" [
      "networkmanager.nix"
      "virtualisation.nix"
    ]
    ++ modules "desktop" [
      "android-mic.nix"
      "common.nix"
      "development.nix"
      "dux-greeter.nix"
      "fonts.nix"
      "gaming.nix"
      "niri.nix"
      "numworks.nix"
      "plasma.nix"
    ];

  age.secrets.nix-secret-key.file = ./nix-secret-key.age;
  nix.settings.secret-key-files = config.age.secrets.nix-secret-key.path;

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
    extraEntries = {
      "opencore.conf" = ''
        title OpenCore
        efi /EFI/OC/OpenCore.efi
        sort-key z_opencore
      '';
    };
  };
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  fileSystems = {
    "/".options = [ "compress=zstd" ];
    "/home".options = [ "compress=zstd" ];
    "/nix".options = [
      "compress=zstd"
      "noatime"
    ];
    "/srv/windows".noCheck = true;
    "/srv/storage".noCheck = true;
  };

  zramSwap.enable = true;
  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 16 * 1024;
    }
  ];

  boot.plymouth.theme = "details";
  boot.plymouth.extraConfig = ''
    [Daemon]
    UseSimpledrm=1
    DeviceScale=2
  '';

  environment.systemPackages = with pkgs; [ amdgpu_top ];
  services.lact.enable = true;
  hardware.amdgpu.overdrive.enable = true;

  services.kmscon.config.font-size = 32;

  services.displayManager.dux-greeter.compositor.customConfig = ''
    output "HDMI-A-1" { scale 1.67; }
  '';

  programs.java.symlink = {
    enable = true;
    packages = {
      openjdk-8 = "${pkgs.openjdk8}/lib/openjdk";
      openjdk-25 = "${pkgs.openjdk25}/lib/openjdk";
    };
  };

  services.sunshine.enable = true;

  system.stateVersion = "26.11";
}
