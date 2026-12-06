{
  lib,
  buildNpmPackage,
  fetchurl,

  nodejs_22,
  systemdLibs,
}:

buildNpmPackage (finalAttrs: {
  pname = "nwlink";
  version = "1.0.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/nwlink/-/nwlink-${finalAttrs.version}.tgz";
    hash = "sha256-rdnRyMAfeqsz/enUoqarpzrcuBIAXBs37IE7k76CYbA=";
  };

  nodejs = nodejs_22;

  npmDepsHash = "sha256-+LGeypOUP+jcDmcpShzUdICp9CADDqL0maJCJMHyrd4=";

  postPatch = ''
    ln -s ${./package-lock.json} package-lock.json
  '';

  dontNpmBuild = true;

  buildInputs = [
    systemdLibs
  ];

  env.NIX_CFLAGS_COMPILE = "-std=c++17";

  meta = {
    description = "Command-line interface to your NumWorks calculator";
    homepage = "https://numworks.com/";
    license = lib.licenses.unfree;
    platforms = lib.platforms.linux;
  };
})
