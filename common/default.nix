{
  pkgs,
  config,
  hostName,
  ...
}:

{
  imports = [
    ./modules
    ./locale.nix
    ./services.nix
  ];

  networking.hostName = hostName;

  nix.package = pkgs.nixVersions.latest;
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-public-keys = [
      "fednyan-1:bCiSYyO2TilONdBbhw+ReVT7chkCy/Rkan4hxR6jvA0="
    ];
  };
  nix.gc.automatic = true;
  nix.optimise.automatic = true;

  nixpkgs.config.allowUnfree = true;

  hardware.enableRedistributableFirmware = true;
  services.fwupd.enable = true;

  services.xserver.xkb.layout = "fr";
  console.useXkbConfig = true;
  services.kmscon.useXkbConfig = true;

  users.users.nyan = {
    description = "Nyan";
    isNormalUser = true;
    extraGroups = [
      "wheel"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE5fOUA77PVAN7hUbaEsj2ihf8hXXoINJu78gJ3pkr7f nyan@nyarch-2025-06-19"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG7MyxmY3jX3tSohvBKSm8Pvz2BO6txw+SLmxGLH1zo6 u0_a440@localhost" # nyanplus
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICu8qjIXVv1nFoceKQ4+EcSQUOct6/DlLfrKVXd8s7jo nyan@fedpad"
      "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBI2Brcm009YmZLx9ygqjdFsbuldyITfYicMp7SRUfCChxFBWlakIj2OZr+SSIf+IVYIUEFTBEI5vH9MSg8QefJe9VgPwVb3fFQOS9Vaftwnb8xLVWkjbU877rQDnm+Dazg== u0_a373@localhost" # nyantab
    ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  programs.nh.enable = true;
  programs.git = {
    enable = true;
    config = {
      init.defaultBranch = "main";
      core.autocrlf = "input";
      user = {
        name = "Nyan";
        email = "graphical.target@gmail.com";
        signingkey = "${config.users.users.nyan.home}/.ssh/id_ed25519";
      };
      gpg.format = "ssh";
      commit.gpgsign = true;
      tag.gpgsign = true;
    };
  };
  programs.htop.enable = true;

  environment.variables = {
    EDITOR = "micro";
  };

  environment.systemPackages = with pkgs; [
    micro
    wget
    file
    osc
    killall
    unzip
    pciutils
    usbutils
    dust
    ncdu
    fastfetch

    nvd

    gh
    dix
    git-credential-manager
    agenix
  ];
}
