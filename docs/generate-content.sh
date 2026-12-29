#!/usr/bin/env bash
set -euo pipefail

partials=build/generated/modules/ROOT/partials
mkdir -p "$partials"
{
  echo "|==="
  echo "|Package |Version"
  echo
  for file in pkgs/*.nix; do
    version="$(sed -n 's/^  version = "\(.*\)";$/\1/p' "$file")"
    if [ -n "$version" ]; then
      echo "|$(basename "$file" .nix) |$version"
    fi
  done
  echo "|==="
} > "$partials/versions.adoc"
