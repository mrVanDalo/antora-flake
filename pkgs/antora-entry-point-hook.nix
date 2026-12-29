# Setup hook that adds a package.json to $out, which points to the installed
# module. This simplifies the extension path from
#
#     ${package}/lib/node_modules/<module name>
#
# to
#
#     ${package}
{
  jq,
  lib,
  makeSetupHook,
  writeText,
}:
makeSetupHook { name = "antora-entry-point-hook"; } (
  writeText "antora-entry-point-hook.sh" ''
    writeAntoraEntryPoint() {
      if [ -z "''${antoraModuleName-}" ]; then
        echo "antoraModuleName is not set" >&2
        exit 1
      fi

      local moduleDirectory="lib/node_modules/$antoraModuleName"
      if [ ! -f "$out/$moduleDirectory/package.json" ]; then
        echo "module $antoraModuleName is not installed in $out/$moduleDirectory" >&2
        exit 1
      fi

      # Node.js does not follow the main field of a second package.json, so the
      # entry point must name the file itself.
      ${lib.getExe jq} --exit-status --arg moduleDirectory "$moduleDirectory" \
        '{ main: "./\($moduleDirectory)/\(.main // error("main is not set"))" }' \
        "$out/$moduleDirectory/package.json" > "$out/package.json"
    }

    postInstallHooks+=(writeAntoraEntryPoint)
  ''
)
