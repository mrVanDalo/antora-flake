{
  antora,
  buildNpmPackage,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:
buildNpmPackage rec {
  pname = "antora-mermaid-extension";
  version = "0.0.8";

  dontNpmBuild = true;

  src = fetchFromGitHub {
    owner = "snt";
    repo = pname;
    tag = "v${version}";
    hash = "sha256-mz6t07/D3oFPN11MptAXnetqGFmuxT0aTFW6d3DUlnQ=";
  };

  npmDepsHash = "sha256-Rj17mkpkpcrvaM1lltlD0YkebL9qat6U+vLupq/n0Oc=";

  # Prevent tests from failing because they are fetching data at runtime.
  postPatch = ''
    substituteInPlace package.json --replace '"_mocha"' '""'
  '';


  passthru = {
    tests.run = antora.tests.run.override {
      #antora-lunr-extension-test = true;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Antora Mermaid Extension";
    homepage = "https://github.com/snt/antora-mermaid-extension";
    license = lib.licenses.mpl20;

    longDescription = ''
      This Antora extension is intended to be passed to `antora`'s `--extension`
      flag or injected into the [`antora.extensions`
      key](https://docs.antora.org/antora/3.1/extend/enable-extension).
    '';

    maintainers = [ lib.maintainers.mrvandalo ];
    platforms = lib.platforms.all;
  };
}
