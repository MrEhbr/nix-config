{ config, lib, ... }:

let
  cfg = config.my.programs.worktrunk;
  worktreeRoot = "${config.home.homeDirectory}/.worktrees";
  direnvLayouts = "${config.xdg.cacheHome}/direnv/layouts";
in
{
  options.my.programs.worktrunk.enable = lib.mkEnableOption "worktrunk";

  config = lib.mkIf cfg.enable {
    programs.worktrunk = {
      enable = true;
      enableFishIntegration = true;
      settings = {
        skip-shell-integration-prompt = true;
        worktree-path = "${worktreeRoot}/{{ repo }}/{{ branch | sanitize }}";

        pre-start = {
          copy = "wt step copy-ignored";
        };

        post-remove = {
          direnv-cache = "rm -rf ${direnvLayouts}/$(printf %s {{ worktree_path }} | shasum | cut -d ' ' -f 1)";
          rex-tab = "rex do worktree_close path={{ worktree_path }} >/dev/null 2>&1 || true";
        };

        aliases = {
          sync = "git fetch && wt step rebase {{ remote }}/{{ default_branch }}";
        };

        step = {
          copy-ignored = {
            exclude = [
              ".venv/"
              ".direnv/"
              "result"
              "result-*"
            ];
          };
        };
      };
    };

    programs.direnv.config = lib.mkIf config.my.programs.direnv.enable {
      whitelist = {
        prefix = [ worktreeRoot ];
      };
    };
  };
}
