# antora-flake

Nix packages for [Antora](https://antora.org) and its extensions.

| Package | Purpose | Playbook key |
| --- | --- | --- |
| `antora` | Generates the documentation site | |
| `antora-collector-extension` | Runs commands and imports the generated files as content | `antora.extensions` |
| `antora-lunr-extension` | Adds offline full-text search | `antora.extensions` |
| `antora-mermaid-extension` | Renders Mermaid diagrams in the browser | `antora.extensions` |
| `antora-pdf-extension` | Exports the site as PDF files | `antora.extensions` |
| `asciidoctor-tabs` | Adds a tabs block | `asciidoc.extensions` |

## Usage

This example builds the documentation of a project with all extensions. Remove the
extensions that you do not need.

```text
flake.nix
docs/antora.yml
docs/modules/ROOT/nav.adoc
docs/modules/ROOT/pages/index.adoc
```

`flake.nix`, where you replace `<url of this repository>`:

```nix
{
  inputs = {
    antora-flake.url = "<url of this repository>";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      perSystem =
        { pkgs, inputs', ... }:
        let
          antoraPackages = inputs'.antora-flake.packages;
          tabsAssets = "${antoraPackages.asciidoctor-tabs}/lib/node_modules/@asciidoctor/tabs/dist";

          playbook = pkgs.writers.writeJSON "antora-playbook.json" {
            site = {
              title = "My Project";
              start_page = "my-project::index.adoc";
            };
            content.sources = [
              {
                url = "~+"; # the directory in which you start the command
                start_path = "docs";
                branches = "HEAD";
              }
            ];
            ui = {
              bundle.url = "${pkgs.antora-ui-default}/ui-bundle.zip";
              # Only asciidoctor-tabs needs these files.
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
              "${antoraPackages.antora-collector-extension}"
              "${antoraPackages.antora-pdf-extension}"
              {
                require = "${antoraPackages.antora-lunr-extension}";
                languages = [
                  "en"
                  "de"
                ];
              }
              {
                require = "${antoraPackages.antora-mermaid-extension}";
                mermaid_initialize_options = {
                  start_on_load = true;
                  theme = "neutral";
                };
              }
            ];
            asciidoc.extensions = [ "${antoraPackages.asciidoctor-tabs}" ];
          };
        in
        {
          packages.documentation = pkgs.writeShellApplication {
            name = "documentation";
            runtimeInputs = [
              antoraPackages.antora
              pkgs.asciidoctor-with-extensions # asciidoctor-pdf for the PDF export
            ];
            text = ''
              mkdir -p build
              install -m 644 ${playbook} build/antora-playbook.json
              # Files from the Nix store are read-only, so a second build cannot
              # overwrite them without --clean.
              antora --clean --to-dir "$PWD/build/site" build/antora-playbook.json
            '';
          };
        };
    };
}
```

`docs/antora.yml`:

```yaml
name: my-project
title: My Project
version: ~
nav:
  - modules/ROOT/nav.adoc
```

`docs/modules/ROOT/nav.adoc`:

```asciidoc
* xref:index.adoc[]
```

Add `build/` to `.gitignore`. Antora needs a Git repository with at least one commit.
Then build the site from the root of the project:

```console
nix run .#documentation
```

The site is in `build/site`. Each build deletes the previous content of this directory.

## Extension examples

### Mermaid

```asciidoc
[mermaid]
....
graph LR
  source --> site
....
```

The browser of the reader loads the Mermaid library from `cdn.jsdelivr.net`. Set
`mermaid_library_url` next to `require` to use your own copy.

### Tabs

```asciidoc
[tabs]
====
NixOS::
+
Add the package to `environment.systemPackages`.

Debian::
+
Run `apt install my-project`.
====
```

### Lunr

The search field appears in the navigation bar without changes to your pages.
`languages` selects the languages of the search index.

### Collector

The collector runs a command before the build and imports the files that the command
creates. Both paths start at the root of the project. Add this to `docs/antora.yml`:

```yaml
ext:
  collector:
    run:
      command: bash docs/generate-pages.sh
    scan:
      dir: build/generated
```

`docs/generate-pages.sh` creates the files in the Antora directory layout:

```bash
pages=build/generated/modules/ROOT/pages
mkdir -p "$pages"
printf '= Generated Page\n\nCreated during the build.\n' > "$pages/generated.adoc"
```

Link the page in `nav.adoc` with `* xref:generated.adoc[]`. The command runs with your
permissions, so only use content sources that you trust.

### PDF

The extension creates one PDF file for each component from its navigation. The file is
in `build/site/my-project/_exports`. It shows Mermaid diagrams as source text and tabs
as a list.

To change the export, set the path of a configuration file in the playbook:

```nix
{
  require = "${antoraPackages.antora-pdf-extension}";
  config_file = "~+/docs/antora-assembler.yml";
}
```

For example, this `docs/antora-assembler.yml` merges the sections of all pages into one
outline:

```yaml
assembly:
  section_merge_strategy: fuse
```

The extension needs Antora 3.2 or later. With an older version it creates no PDF files
and reports no error. Use the package `antora` from this flake, because nixpkgs has
version 3.1.

## Maintenance

- `nix flake check` builds all packages and a test site that uses them.
- `update-packages` in the development shell updates versions and hashes.
