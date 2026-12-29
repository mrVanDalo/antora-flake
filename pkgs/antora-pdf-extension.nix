{
  antoraEntryPointHook,
  buildNpmPackage,
  fetchFromGitLab,
  lib,
}:
buildNpmPackage rec {
  pname = "antora-pdf-extension";
  version = "1.0.1";

  src = fetchFromGitLab {
    owner = "antora";
    repo = "antora-assembler";
    tag = "v${version}";
    hash = "sha256-32aTJWr4tS8pKdRZ5vEGCIGTYvDaeHcKUXpw/Y8Cxlg=";
  };

  npmDepsHash = "sha256-EwryKzIvDWJ/e90I/rrRjyJif0HzP+ver47mrf/EGtM=";
  dontNpmBuild = true;

  # npmInstallHook names the module after the repository instead of the workspace
  # member. npm links members to the source tree, so these links are removed.
  # The extension needs the assembler member at runtime.
  installPhase = ''
    runHook preInstall

    npm prune --omit=dev --no-save --workspace=packages/pdf-extension

    moduleDirectory="$out/lib/node_modules/$antoraModuleName"
    mkdir --parents "$moduleDirectory/node_modules"
    cp --recursive packages/pdf-extension/. "$moduleDirectory"
    cp --recursive node_modules/. "$moduleDirectory/node_modules"
    find "$moduleDirectory/node_modules" -xtype l -delete
    cp --recursive packages/assembler "$moduleDirectory/node_modules/@antora/assembler"

    runHook postInstall
  '';

  nativeBuildInputs = [ antoraEntryPointHook ];
  antoraModuleName = "@antora/pdf-extension";

  passthru.updateArguments = [ ];

  meta = {
    description = "Antora extension that exports the pages of a site as PDF files";
    homepage = "https://gitlab.com/antora/antora-assembler";
    license = lib.licenses.mpl20;
    maintainers = [ lib.maintainers.mrVanDalo ];
    platforms = lib.platforms.all;
  };
}
