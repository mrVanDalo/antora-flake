{
  antoraEntryPointHook,
  fetchFromGitHub,
  lib,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "asciidoctor-tabs";
  version = "1.0.0-beta.6";

  src = fetchFromGitHub {
    owner = "asciidoctor";
    repo = "asciidoctor-tabs";
    tag = "v${version}";
    hash = "sha256-hPDxKnNk4Jm+xMgCIakJPBOLDTtVfsq2Gf+TRz6TffU=";
  };

  dontBuild = true;

  # The module has no dependencies, and upstream commits the compiled files.
  installPhase = ''
    runHook preInstall

    moduleDirectory="$out/lib/node_modules/$antoraModuleName"
    mkdir --parents "$moduleDirectory"
    cp --recursive --dereference js/dist js/lib js/package.json "$moduleDirectory"

    runHook postInstall
  '';

  nativeBuildInputs = [ antoraEntryPointHook ];
  antoraModuleName = "@asciidoctor/tabs";

  # Upstream only publishes prereleases so far.
  passthru.updateArguments = [ "--version=unstable" ];

  meta = {
    description = "Asciidoctor.js extension that adds a tabs block";
    homepage = "https://github.com/asciidoctor/asciidoctor-tabs";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.mrVanDalo ];
    platforms = lib.platforms.all;
  };
}
