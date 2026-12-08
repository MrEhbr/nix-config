{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.my.programs.resh.enable = lib.mkEnableOption "resh";

  config = lib.mkIf config.my.programs.resh.enable {
    home.packages = [ pkgs.resh ];
  };
}
