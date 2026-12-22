{ config, lib, ... }:

{
  options.my.programs.ghostty.enable = lib.mkEnableOption "ghostty config";

  config = lib.mkIf config.my.programs.ghostty.enable {
    home.file.".config/ghostty/config".source = ../config/ghostty/config;
  };
}
