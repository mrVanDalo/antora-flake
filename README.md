# antora-flake

Nix packages for [Antora](https://antora.org) and its extensions:

- `antora`
- `antora-collector-extension`
- `antora-lunr-extension`
- `antora-mermaid-extension`
- `antora-pdf-extension`
- `asciidoctor-tabs`

The [documentation](https://mrvandalo.github.io/antora-flake/) shows how to use them.
Its sources are in [`docs`](docs).

## Maintenance

- `nix run .#documentation` builds the documentation in `build/site`.
- `nix flake check` builds all packages and the documentation.
- `update-packages` in the development shell updates versions and hashes.
