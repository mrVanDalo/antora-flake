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

Put the store path of a package into the playbook key from the table:

```nix
{
  antora.extensions = [ "${packages.antora-lunr-extension}" ];
  asciidoc.extensions = [ "${packages.asciidoctor-tabs}" ];
}
```

[`nix/checks.nix`](nix/checks.nix) contains a complete playbook that uses all packages.

Some extensions have requirements:

- **Mermaid** loads its library from `cdn.jsdelivr.net` in the browser of the
  reader. Set `mermaid_library_url` to use your own copy.
- **PDF** needs Antora 3.2 or later. With an older version it creates no PDF files
  and reports no error. Use the package `antora` from this flake, because nixpkgs
  has version 3.1. The extension also needs the command `asciidoctor-pdf`, for
  example from the nixpkgs package `asciidoctor-with-extensions`.
- **Tabs** needs its style sheet and script in the user interface. The playbook in
  `nix/checks.nix` shows the necessary `supplemental_files`.

## Maintenance

- `nix flake check` builds all packages and a test site that uses them.
- `update-packages` in the development shell updates versions and hashes.
