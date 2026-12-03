{
  config,
  lib,
  ...
}:
let
  home = config.home.homeDirectory;
in
{
  options.my.work.enable = lib.mkEnableOption "work git settings";

  config = lib.mkIf config.my.work.enable {
    programs.git.includes = [
      {
        path = "${home}/Work/.gitconfig";
        condition = "gitdir:${home}/Work/";
      }
    ];
  };
}
