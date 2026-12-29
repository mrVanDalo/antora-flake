{
  perSystem =
    { pkgs, ... }:
    let
      antoraEntryPointHook = pkgs.callPackage ../pkgs/antora-entry-point-hook.nix { };
      callExtension = path: pkgs.callPackage path { inherit antoraEntryPointHook; };
    in
    {
      packages = {
        antora = pkgs.callPackage ../pkgs/antora.nix { };
        antora-collector-extension = callExtension ../pkgs/antora-collector-extension.nix;
        antora-lunr-extension = callExtension ../pkgs/antora-lunr-extension.nix;
        antora-mermaid-extension = callExtension ../pkgs/antora-mermaid-extension.nix;
        antora-pdf-extension = callExtension ../pkgs/antora-pdf-extension.nix;
        asciidoctor-tabs = callExtension ../pkgs/asciidoctor-tabs.nix;
      };
    };
}
