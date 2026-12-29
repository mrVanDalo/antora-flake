{ inputs, ... }:
{

  imports = [ inputs.devshell.flakeModule ];

  perSystem =
    {
      pkgs,
      lib,
      self',
      system,
      ...
    }:
    {

      # allow unfree packages
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      devshells.default = {

        commands = [
          {
            help = "example command";
            name = "example";
            command = "echo 'this is an example command'";
          }
          {
            help = "update the version and hashes of every package";
            name = "update-packages";
            command = lib.concatMapStringsSep "\n" (
              name:
              lib.escapeShellArgs (
                [
                  (lib.getExe pkgs.nix-update)
                  "--flake"
                ]
                ++ self'.packages.${name}.updateArguments
                ++ [ name ]
              )
            ) (lib.attrNames (lib.filterAttrs (_: package: package ? updateArguments) self'.packages));
          }
        ];

        packages = [
          # packages used in commands or in devshell
        ];
      };
    };
}
