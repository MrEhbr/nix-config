{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.programs.rex.enable = lib.mkEnableOption "rex";

  config = lib.mkIf config.my.programs.rex.enable {
    programs.rex.enable = true;

    services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

    # Rex terminals: the server's own rex first in PATH.
    programs.fish.shellInitLast = ''
      if set -q REX_BIN_DIR
        fish_add_path --path --prepend --move $REX_BIN_DIR
      end
    '';
  };
}
