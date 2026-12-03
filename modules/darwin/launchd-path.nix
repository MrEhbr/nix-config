{ config, lib, ... }:
let
  inherit (config.system) primaryUser;
  home = config.users.users.${primaryUser}.home;
  path = lib.concatStringsSep ":" [
    (lib.replaceStrings [ "$HOME" ] [ home ] config.environment.systemPath)
    "${config.homebrew.prefix}/bin"
  ];
in
{
  # PATH of every launchd user service, GUI apps included; takes effect at the next login.
  system.activationScripts.postActivation.text = ''
    launchctl config user path ${lib.escapeShellArg path}
  '';
}
