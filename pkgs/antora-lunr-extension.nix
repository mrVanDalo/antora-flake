{
  antoraEntryPointHook,
  buildNpmPackage,
  fetchFromGitLab,
  lib,
}:
buildNpmPackage rec {
  pname = "antora-lunr-extension";
  version = "1.0.0-alpha.13";

  src = fetchFromGitLab {
    owner = "antora";
    repo = "antora-lunr-extension";
    tag = "v${version}";
    hash = "sha256-eDYCDE3xVcJoQ32tf1v8rUf2l1ovP+JKPSdILZW1T5o=";
  };

  npmDepsHash = "sha256-sp9pwrV2NsWIMkHDfZ8oyyQXDzfrVJxzsxO/y2DKzlw=";

  # The default build script runs tests and a linter that need network access.
  npmBuildScript = "compile";

  nativeBuildInputs = [ antoraEntryPointHook ];
  antoraModuleName = "@antora/lunr-extension";

  # Upstream only publishes prereleases so far.
  passthru.updateArguments = [ "--version=unstable" ];

  meta = {
    description = "Antora extension that adds offline full-text search powered by Lunr";
    homepage = "https://gitlab.com/antora/antora-lunr-extension";
    license = lib.licenses.mpl20;
    maintainers = [ lib.maintainers.mrVanDalo ];
    platforms = lib.platforms.all;
  };
}
