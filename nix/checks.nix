{
  perSystem =
    { pkgs, self', ... }:
    {
      # Builds the documentation and checks the output of each extension.
      checks.documentation =
        pkgs.runCommand "documentation-check"
          {
            nativeBuildInputs = [
              self'.packages.documentation
              pkgs.gitMinimal
            ];
          }
          ''
            export HOME="$NIX_BUILD_TOP"
            mkdir project
            cp --recursive --no-preserve=mode ${../docs} project/docs
            cp --recursive --no-preserve=mode ${../pkgs} project/pkgs
            cd project
            git init --quiet
            git add .
            git -c user.name=test -c user.email=test@localhost commit --quiet --message documentation

            documentation

            expect() {
              grep --quiet --fixed-strings -- "$2" "build/site/$1" || {
                echo "$1 does not contain: $2" >&2
                exit 1
              }
            }

            expect mermaid.html 'class="mermaid content"'
            expect mermaid.html 'mermaid.initialize('
            expect tabs.html 'class="ulist tablist"'
            expect tabs.html '_/js/tabs.js'
            expect _/js/tabs.js 'tablist'
            expect _/css/tabs.css 'tablist'
            expect lunr.html 'id="search-input"'
            expect search-index.js 'Mermaid'
            expect collector.html '>${self'.packages.antora.version}</p>'
            expect _exports/index.pdf '%PDF'

            cp --recursive build/site "$out"
          '';
    };
}
