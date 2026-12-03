{
  config,
  pkgs,
  lib,
  ...
}:
let
  localToml = "~/.config/sesh/local.toml";

  # Add a session to local.toml if path not already present.
  # Usage: sesh-add <path>
  sesh-add = pkgs.writeShellScriptBin "sesh-add" ''
    dir="''${1:-.}"
    dir="$(cd "$dir" && pwd)"
    path="''${dir/#$HOME/\~}"
    name="$(basename "$(dirname "$dir")")/$(basename "$dir")"
    config="$HOME/.config/sesh/local.toml"

    touch "$config"
    if grep -qF "path = \"$path\"" "$config"; then
      echo "Already exists: $name ($path)"
      exit 0
    fi

    printf '\n[[session]]\nname = "%s"\npath = "%s"\n' "$name" "$path" >>"$config"
    echo "Added: $name ($path)"
  '';

  # Preview a sesh target: onefetch for git repos, eza tree otherwise.
  # Usage: sesh-preview <path>
  sesh-preview = pkgs.writeShellScriptBin "sesh-preview" ''
    target="''${1:-.}"
    ${pkgs.onefetch}/bin/onefetch "$target" \
      --no-art --no-color-palette \
      -d version -d created -d dependencies -d churn -d size -d url -d contributors \
      2>/dev/null && exit 0
    exec ${pkgs.eza}/bin/eza --tree --color=always --icons -L 2 "$target"
  '';

in
{
  options.my.programs.sesh.enable = lib.mkEnableOption "sesh";

  config = lib.mkIf config.my.programs.sesh.enable {
    home.packages = [
      sesh-add
      sesh-preview
    ];

    programs.sesh = {
      enable = true;
      enableTmuxIntegration = false;
      enableAlias = false;
      settings = {
        sort_order = [
          "tmux"
          "config"
          "zoxide"
        ];
        dir_length = 2;
        tui = {
          prompt = "⚡ ";
          pointer = "❯";
          placeholder = "Search sessions…";
          show_icons = true;
          preview = true;
          preview_border = "thick";
          group_separator = true;
        };
        icons = {
          tmux.color = "bright-green";
          config.color = "bright-yellow";
        };
        import = [ localToml ];
        default_session = {
          preview_command = "sesh-preview {}";
        };
        session = [
          {
            name = "base";
            path = "~";
          }
          {
            name = "config/sesh";
            icon = "";
            path = "~/.config/sesh";
            startup_command = "nvim local.toml";
            preview_command = "bat --color=always ${localToml}";
          }
        ];
      };
    };
  };
}
