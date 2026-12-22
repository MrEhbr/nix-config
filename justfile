default:
    @just --list

# Build HOST without activating it
[macos]
build host:
    nh darwin build . --hostname {{ host }}

# Build HOST without activating it
[linux]
build host:
    nh os build . --hostname {{ host }}

# Build and activate HOST
[macos]
switch host:
    nh darwin switch . --hostname {{ host }}

# Build and activate HOST
[linux]
switch host:
    nh os switch . --hostname {{ host }}

# Build the standalone Home Manager config for HOST
home-build host:
    nh home build . --configuration {{ host }}

# Build and activate the standalone Home Manager config for HOST
home-switch host:
    nh home switch . --configuration {{ host }} --backup-extension backup

# Activate the previous generation
[macos]
rollback:
    sudo darwin-rebuild --rollback

# Activate the previous generation
[linux]
rollback:
    nh os rollback

# List system generations
[macos]
generations:
    sudo darwin-rebuild --list-generations

# List system generations
[linux]
generations:
    nh os info

# Update all flake inputs, or only INPUT
update input="":
    nix flake update {{ input }}

# Build HOST on TARGET and activate it there
deploy host="server" target="ehbr.cloud":
    nix run nixpkgs#nixos-rebuild-ng -- switch --flake .#{{ host }} --target-host {{ target }} --build-host {{ target }} --sudo

# Format all Nix files
fmt:
    nix fmt

# Run deadnix, statix and the formatting check
lint:
    nix build --no-link .#checks.$(nix eval --impure --raw --expr builtins.currentSystem).lint

# Run all flake checks, including building every host for this system
check:
    nix flake check
