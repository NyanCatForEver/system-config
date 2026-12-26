{ pkgs, lib, ... }:

let
  intellij-idea-wrapped = pkgs.symlinkJoin {
    name = "intellij-idea-wrapped";
    paths = [ pkgs.intellij-idea ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/intellij-idea \
        --prefix XDG_DATA_DIRS : ${pkgs.glib.getSchemaDataDirPath pkgs.gsettings-desktop-schemas}
    '';
  };
in
{
  programs.direnv.enable = true;
  programs.java = {
    enable = true;
    binfmt = true;
    package = pkgs.jdk25;
  };
  programs.renderdoc.enable = true;

  programs.ghidra =
    let
      jvmArgs = [
        "-Dsun.java2d.uiScale=2"
        "-Dflatlaf.uiScale=0.75"
        "-Dflatlaf.uiScale.allowScaleDown=true"
      ];
    in
    {
      enable = true;
      package = pkgs.symlinkJoin {
        name = "ghidra-wrapped";
        paths = [ pkgs.ghidra ];

        nativeBuildInputs = [ pkgs.makeWrapper ];

        postBuild = ''
          wrapProgram $out/lib/ghidra/ghidraRun \
            --set _JAVA_OPTIONS ${lib.escapeShellArg (lib.concatStringsSep " " jvmArgs)}
          wrapProgram $out/lib/ghidra/support/pyghidraRun \
            --set _JAVA_OPTIONS ${lib.escapeShellArg (lib.concatStringsSep " " jvmArgs)}
        '';

        passthru = pkgs.niri.passthru;
      };
    };

  environment.shellAliases = {
    zed = "zeditor";
    idea = pkgs.writeShellScript "idea" ''
      intellij-idea "$@" &> /dev/null & disown
    '';
  };

  environment.systemPackages = with pkgs; [
    ripgrep
    fd
    jq
    difftastic

    intellij-idea-wrapped
    zed-editor
    vscode
    helix

    distrobox

    nushell

    libqalculate
    speedcrunch

    python3
    uv
    ruff
    ty

    nixfmt
    nixd

    visualvm
    keystore-explorer

    pnpm
    deno

    xxd
    okteta
    imhex
    cutter
    cutterPlugins.rz-ghidra
    rizin
    rizinPlugins.rz-ghidra

    apitrace

    antigravity-cli
    mistral-vibe
  ];
}
