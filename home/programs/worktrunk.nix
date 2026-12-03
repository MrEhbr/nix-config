{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.programs.worktrunk;
  tmuxEnabled = config.my.programs.tmux.enable;
  worktreeRoot = "${config.home.homeDirectory}/.worktrees";
  direnvLayouts = "${config.xdg.cacheHome}/direnv/layouts";

  # Usage: tmux-worktree-window <worktree-path> <window-name>
  worktreeWindow = pkgs.writeShellApplication {
    name = "tmux-worktree-window";
    runtimeInputs = [
      pkgs.tmux
      pkgs.gawk
    ];
    text = ''
      path=$1
      name=$2
      tab=$(printf '\t')

      win=$(tmux list-panes -s -F "#{window_id}$tab#{@worktree}$tab#{pane_current_path}" |
        awk -F '\t' -v p="$path" '!found && ($2 == p || $3 == p) { print $1; found = 1 }')

      if [ -z "$win" ]; then
        win=$(tmux new-window -P -F '#{window_id}' -n "$name" -c "$path")
        tmux set-option -w -t "$win" @worktree "$path"
        tmux send-keys -t "$win" nvim Enter
      fi
      tmux select-window -t "$win"
    '';
  };

  # Kills windows tagged with the worktree path, except the one running the caller.
  # Usage: tmux-worktree-close <worktree-path>
  worktreeClose = pkgs.writeShellApplication {
    name = "tmux-worktree-close";
    runtimeInputs = [
      pkgs.tmux
      pkgs.gawk
    ];
    text = ''
      path=$1
      tab=$(printf '\t')

      windows=$(tmux list-windows -a -F "#{window_id}$tab#{@worktree}" 2>/dev/null) || exit 0
      self=""
      if [ -n "''${TMUX_PANE:-}" ]; then
        self=$(tmux display-message -p -t "$TMUX_PANE" '#{window_id}')
      fi

      awk -F '\t' -v p="$path" -v s="$self" '$2 == p && $1 != s { print $1 }' <<<"$windows" |
        while read -r win; do
          tmux kill-window -t "$win"
        done
    '';
  };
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
        }
        // lib.optionalAttrs tmuxEnabled {
          tmux-window = "${lib.getExe worktreeClose} {{ worktree_path }}";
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

    programs.tmux.extraConfig = lib.mkIf tmuxEnabled ''
      bind -N 'Worktrunk: open worktree window' w display-popup -E -w 85% -h 80% -d '#{pane_current_path}' -T 'Worktrees' "${lib.getExe config.programs.worktrunk.package} switch --no-cd -x ${lib.getExe worktreeWindow} -- '{{ worktree_path }}' '{{ branch | sanitize }}'"
    '';

    programs.direnv.config = lib.mkIf config.my.programs.direnv.enable {
      whitelist = {
        prefix = [ worktreeRoot ];
      };
    };
  };
}
