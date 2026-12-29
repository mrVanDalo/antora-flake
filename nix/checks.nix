{
  perSystem =
    { pkgs, self', ... }:
    let
      extensions = self'.packages;

      tabsAssets = "${extensions.asciidoctor-tabs}/lib/node_modules/@asciidoctor/tabs/dist";

      playbook = pkgs.writers.writeJSON "antora-playbook.json" {
        site.title = "Extensions";
        content.sources = [ { url = "/build/site"; } ];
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
          ];
        };
        antora.extensions = [
          "${extensions.antora-collector-extension}"
          "${extensions.antora-lunr-extension}"
          "${extensions.antora-mermaid-extension}"
          "${extensions.antora-pdf-extension}"
        ];
        asciidoc.extensions = [
          "${extensions.asciidoctor-tabs}"
        ];
      };
    in
    {
      # Builds one site with all extensions and checks the output of each one.
      checks.site =
        pkgs.runCommand "antora-extensions-site"
          {
            nativeBuildInputs = [
              self'.packages.antora
              pkgs.asciidoctor-with-extensions
              pkgs.gitMinimal
              pkgs.nodejs
            ];
          }
          ''
            export HOME="$NIX_BUILD_TOP"
            cp --recursive --no-preserve=mode ${../tests/site} site
            git -C site init --quiet
            git -C site add .
            git -C site -c user.name=test -c user.email=test@localhost commit --quiet --message site

            substitute ${playbook} playbook.json --replace-fail /build/site "$PWD/site"
            antora --cache-dir "$PWD/cache" --to-dir "$out" playbook.json

            expect() {
              grep --quiet --recursive --fixed-strings -- "$2" "$out/$1" || {
                echo "$1 does not contain: $2" >&2
                exit 1
              }
            }

            page=extensions/index.html
            expect "$page" 'class="mermaid content"'
            expect "$page" 'mermaid.initialize('
            expect "$page" 'class="ulist tablist"'
            expect "$page" '_/js/tabs.js'
            expect _/js/tabs.js 'tablist'
            expect _/css/tabs.css 'tablist'
            expect "$page" 'id="search-input"'
            expect search-index.js 'Mermaid'
            expect extensions/generated.html 'Collected content.'

            pdfFiles="$(find "$out" -name '*.pdf' -size +0)"
            if [ -z "$pdfFiles" ]; then
              echo "the site contains no PDF file" >&2
              exit 1
            fi
          '';
    };
}
