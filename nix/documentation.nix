{
  perSystem =
    { pkgs, self', ... }:
    let
      antoraPackages = self'.packages;

      tabsAssets = "${antoraPackages.asciidoctor-tabs}/lib/node_modules/@asciidoctor/tabs/dist";

      playbook = pkgs.writers.writeJSON "antora-playbook.json" {
        site.title = "antora-flake";
        content.sources = [
          {
            url = "~+"; # the directory in which the command starts
            start_path = "docs";
            branches = "HEAD";
          }
        ];
        runtime.log.failure_level = "warn";
        ui = {
          bundle.url = "${pkgs.antora-ui-default}/ui-bundle.zip";
          supplemental_files = [
            {
              path = "css/tabs.css";
              contents = "${tabsAssets}/css/tabs.css";
            }
            {
              path = "js/tabs.js";
              contents = "${tabsAssets}/js/tabs.js";
            }
            {
              path = "partials/head-meta.hbs";
              contents = ''
                <link rel="stylesheet" href="{{{uiRootPath}}}/css/tabs.css">
                <script defer src="{{{uiRootPath}}}/js/tabs.js"></script>
              '';
            }
            {
              # The default header contains a menu with placeholder entries.
              path = "partials/header-content.hbs";
              contents = ''
                <header class="header">
                  <nav class="navbar">
                    <div class="navbar-brand">
                      <a class="navbar-item" href="{{{or site.url siteRootPath}}}">{{site.title}}</a>
                      <div class="navbar-item search hide-for-print">
                        <div id="search-field" class="field">
                          <input id="search-input" type="text" placeholder="Search the docs">
                        </div>
                      </div>
                    </div>
                  </nav>
                </header>
              '';
            }
          ];
        };
        antora.extensions = [
          "${antoraPackages.antora-collector-extension}"
          "${antoraPackages.antora-lunr-extension}"
          "${antoraPackages.antora-mermaid-extension}"
          "${antoraPackages.antora-pdf-extension}"
        ];
        asciidoc.extensions = [ "${antoraPackages.asciidoctor-tabs}" ];
      };
    in
    {
      packages.documentation = pkgs.writeShellApplication {
        name = "documentation";
        runtimeInputs = [
          antoraPackages.antora
          pkgs.asciidoctor-with-extensions
          pkgs.bash
        ];
        text = ''
          mkdir -p build
          install -m 644 ${playbook} build/antora-playbook.json
          # Files from the Nix store are read-only, so a second build cannot
          # overwrite them without --clean.
          antora --clean --to-dir "$PWD/build/site" "$@" build/antora-playbook.json
        '';
      };
    };
}
