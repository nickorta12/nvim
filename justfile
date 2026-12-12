build:
    rom build .

update:
    nix flake update --accept-flake-config --commit-lock-file

push:
    git push origin

format:
    nix fmt --accept-flake-config

update-ty:
    nix-update --flake --use-github-releases ty
    for system in x86_64-linux aarch64-linux x86_64-darwin aarch64-darwin; do nix-update --flake --version skip --system "$system" ty || exit; done
