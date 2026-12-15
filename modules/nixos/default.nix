{
  inputs,
  user,
  constants,
  ...
}:

{
  imports = [
    ../common
    ./secrets.nix
    ./services
    inputs.agenix.nixosModules.default
  ];

  nix.optimise.automatic = true;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 5 --keep-since 14d";
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit user constants; };
    users.${user} = import ../../home/linux;
    sharedModules = [ inputs.rex.homeManagerModules.default ];
  };
}
