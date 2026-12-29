{
  buildNpmPackage,
  fetchFromGitLab,
  lib,
}:
buildNpmPackage rec {
  pname = "antora";
  version = "3.2.3";

  src = fetchFromGitLab {
    owner = "antora";
    repo = "antora";
    tag = "v${version}";
    hash = "sha256-so21YbjAKf6YCY4fIlnRiNLU7QUUm07JLimdm50Pwqo=";
  };

  npmDepsHash = "sha256-LofVkET6NDBWL3vjTeUrd+xdAVtV8gpj4/JjajvVfrs=";

  # The build script only runs tests and a linter that need network access.
  dontNpmBuild = true;

  postInstall = ''
    mkdir --parents "$out/bin"
    ln --symbolic "$out/lib/node_modules/antora-build/packages/cli/bin/antora" "$out/bin/antora"
  '';

  passthru.updateArguments = [ ];

  meta = {
    description = "Modular documentation site generator for AsciiDoc";
    homepage = "https://antora.org";
    license = lib.licenses.mpl20;
    mainProgram = "antora";
    maintainers = [ lib.maintainers.mrVanDalo ];
    platforms = lib.platforms.all;
  };
}
