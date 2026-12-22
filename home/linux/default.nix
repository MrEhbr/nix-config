{
  config,
  lib,
  pkgs,
  user,
  ...
}:

{
  imports = [ ../. ];

  options.my.packages.toolchain.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Whether to install the C toolchain. Turn off where the distribution provides it.";
  };

  config.home = {
    enableNixpkgsReleaseCheck = false;
    username = "${user}";
    homeDirectory = "/home/${user}";
    packages = pkgs.callPackage ./packages.nix {
      toolchain = config.my.packages.toolchain.enable;
    };
    stateVersion = "25.05";
    sessionVariables = {
      DIRENV_WARN_TIMEOUT = "5m";
      DIRENV_LOG_FORMAT = "";
    };

  };

  config.programs = {
    gpg.enable = true;
  };

}
