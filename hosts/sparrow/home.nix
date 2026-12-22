{ config, lib, ... }:

let
  goPath = "${config.home.homeDirectory}/.local/share/go";
in
{
  my.packages = {
    cli.enable = true;
    dev.enable = true;
    toolchain.enable = false;
  };

  my.programs = {
    fish.enable = true;
    neovim.enable = true;
    starship.enable = true;
    zoxide.enable = true;
    atuin.enable = true;
    eza.enable = true;
    direnv.enable = true;
    bat.enable = true;
    btop.enable = true;
    fzf.enable = true;
    git.enable = true;
    gh.enable = true;
    ssh.enable = true;
    resh.enable = true;
    lazygit.enable = true;
    ghostty.enable = true;
    rex.enable = true;
    tmux.enable = false;
  };

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 5 --keep-since 14d";
    };
  };

  programs.git.settings.url."git@github.com:".insteadOf = "https://github.com/";

  home.sessionVariables = {
    GOPATH = lib.mkForce goPath;
    GOBIN = lib.mkForce "${goPath}/bin";
  };

  programs.fish.shellAliases = {
    update = "sudo cachyos-rate-mirrors && sudo pacman -Syu";
    cleanup = "sudo pacman -Rns (pacman -Qtdq)";
  };
}
