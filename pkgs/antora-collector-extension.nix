{
  antoraEntryPointHook,
  buildNpmPackage,
  fetchFromGitLab,
  lib,
}:
buildNpmPackage rec {
  pname = "antora-collector-extension";
  version = "1.0.3";

  src = fetchFromGitLab {
    owner = "antora";
    repo = "antora-collector";
    tag = "v${version}";
    hash = "sha256-IQw1mzSrTXpkghfhx5O4VxeaDv2+abvqaJmKwy78jrM=";
  };

  npmDepsHash = "sha256-FCOrkn1f1TdqAD/LG0ArNGABMraRdIhhhjbLEu1SHaU=";
  dontNpmBuild = true;

  # npmInstallHook names the module after the repository instead of the workspace
  # member. npm links members to the source tree, so these links are removed.
  installPhase = ''
    runHook preInstall

    npm prune --omit=dev --no-save --workspace=packages/collector-extension

    moduleDirectory="$out/lib/node_modules/$antoraModuleName"
    mkdir --parents "$moduleDirectory/node_modules"
    cp --recursive packages/collector-extension/. "$moduleDirectory"
    cp --recursive node_modules/. "$moduleDirectory/node_modules"
    find "$moduleDirectory/node_modules" -xtype l -delete

    runHook postInstall
  '';

  nativeBuildInputs = [ antoraEntryPointHook ];
  antoraModuleName = "@antora/collector-extension";

  passthru.updateArguments = [ ];

  meta = {
    description = "Antora extension that runs commands and imports the generated files as content";
    homepage = "https://gitlab.com/antora/antora-collector";
    license = lib.licenses.mpl20;
    maintainers = [ lib.maintainers.mrVanDalo ];
    platforms = lib.platforms.all;
  };
}
