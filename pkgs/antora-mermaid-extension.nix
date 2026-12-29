{
  antoraEntryPointHook,
  buildNpmPackage,
  fetchFromGitHub,
  lib,
}:
buildNpmPackage rec {
  pname = "antora-mermaid-extension";
  version = "0.0.13";

  src = fetchFromGitHub {
    owner = "snt";
    repo = "antora-mermaid-extension";
    tag = "v${version}";
    hash = "sha256-+dK89JPhpcOUxbfOQ6o1bN8qGINn1LhdeVCVdcOiCTo=";
  };

  npmDepsHash = "sha256-7bpZyNFX5R7kGD5Fd4IsQy23coBtZYb3jE7V49vGj/M=";
  dontNpmBuild = true;

  nativeBuildInputs = [ antoraEntryPointHook ];
  antoraModuleName = "@sntke/antora-mermaid-extension";

  passthru.updateArguments = [ ];

  meta = {
    description = "Antora extension that renders Mermaid diagrams in the browser";
    homepage = "https://github.com/snt/antora-mermaid-extension";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.mrVanDalo ];
    platforms = lib.platforms.all;
  };
}
