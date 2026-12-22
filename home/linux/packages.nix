{
  lib,
  pkgs,
  toolchain ? true,
}:

with pkgs;
lib.optionals toolchain [
  gnumake
  libgcc
  glibc
  gcc
  cmake
]
++ [
  # App and package management
  home-manager

  # Media and design tools
  fontconfig
  font-manager

  # Testing and development tools
  sqlite

  # Text and terminal utilities
  rename
  unixtools.ifconfig
  unixtools.netstat

  # File and system utilities
  inotify-tools # inotifywait, inotifywatch - For file system events
  libnotify
  smartmontools
  ethtool
  mtr
  iftop
  tcpdump
  pciutils
  iperf
  arp-scan
]
