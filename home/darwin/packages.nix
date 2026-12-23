{ pkgs, ... }:

with pkgs;
[
  # system integration
  coreutils
  darwin.libiconv
  darwin.trash
  dockutil
  pngpaste
  reattach-to-user-namespace

  # Custom packages
  macism
]
