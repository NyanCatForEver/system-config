{
  lib,
  stdenv,
  fetchFromGitHub,
  fontc,
  gftools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "googlesans-flex";
  version = "6.000";

  src = fetchFromGitHub {
    owner = "googlefonts";
    repo = "googlesans-flex";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ziVDaHdAFgcveDFidLed7NyMmnZQ+g4OHOJvMKQ4Vv0=";
  };

  nativeBuildInputs = [
    fontc
    gftools
  ];

  buildPhase = ''
    runHook preBuild

    mkdir -p fonts/variable
    fontc sources/GoogleSansFlex.glyphspackage --flatten-components --decompose-transformed-components --output-file "fonts/variable/GoogleSansFlex[ROND,SPAC,opsz,slnt,wdth,wght].ttf"
    gftools-gen-spac --inplace "fonts/variable/GoogleSansFlex[ROND,SPAC,opsz,slnt,wdth,wght].ttf" 0 230 --user-min 0 --user-max 100

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/fonts/googlesans-flex
    cp fonts/variable/* $out/share/fonts/googlesans-flex/

    runHook postInstall
  '';

  meta = {
    description = "Google Sans Flex font family";
    homepage = "https://github.com/googlefonts/googlesans-flex";
    changelog = "https://github.com/googlefonts/googlesans-flex/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.ofl;
    maintainers = with lib.maintainers; [ ];
    platforms = lib.platforms.all;
  };
})
