{
  description = "GNU ed as a single self-contained binary";

  nixConfig = {
    extra-substituters = [ "https://unpins.cachix.org" ];
    extra-trusted-public-keys = [ "unpins.cachix.org-1:DDaShjbZ8VvcqxeTcAU3kV9vxZQBlyb7V/uLBHfTynI=" ];
  };

  inputs.unpins-lib.url = "github:unpins/nix-lib";

  # GNU ed, the POSIX line editor. Upstream installs `red` as a /bin/sh
  # wrapper around `ed --restricted`; we drop the script and ship `red` as an
  # alias instead, with a patch that turns restricted mode on when invoked as
  # `red`. Native from pkgsStatic.ed.
  outputs = { self, unpins-lib }:
    let
      lib = unpins-lib.lib;
      withRed = drv: drv.overrideAttrs (o: {
        patches = (o.patches or [ ]) ++ [ ./red-argv0.patch ];
        postInstall = (o.postInstall or "") + ''
          rm -f "$out/bin/red"
        '';
      });
    in
    lib.mkStandaloneFlake {
      inherit self;
      name = "ed";
      smoke = [ "--version" ];
      smokePattern = "GNU ed";

      # One program; the .exe is cosmo and doesn't go through the engine.
      engine = "unpin-llvm";
      multicall = {
        programs = [{ name = "ed"; aliases = [ "red" ]; }];
      };

      build = pkgs: withRed pkgs.pkgsStatic.ed;
      windowsBuild = import ./cosmo.nix { inherit lib withRed; };
    };
}
