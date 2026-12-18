# Water user tools

Run `./nix/hosts/water/mac/install.sh` from the dotfiles checkout on Apple Silicon. This builds the user profile at `~/.local/share/water-tools`, verifies app signatures, and links apps and fonts into empty destinations. Existing files are preserved. The profile symlink keeps the build alive through Nix garbage collection.

Source `nix/hosts/water/mac/shell.sh` after shell initialization to put these binaries first and set the Android, FFmpeg and font paths. On this Mac the login, interactive and noninteractive zsh startup files already source it. Open a new terminal after changes. Use a project virtual environment for Python packages. The shared interpreter is read-only.

The profile uses the repository's locked nixpkgs-unstable revision. The Android SDK evaluation enables license acceptance and the Nix package set allows unfree software. Keep mutable Android SDK installs separate from the store. Hex, Tinycast and Motrix use the upstream Apple Silicon archives pinned in apps.nix. Update their hashes and versions there and rerun install.sh. Use Nix to update the read-only app bundles.

After a rebuild, check `git credential-manager --version`, `python3 -m pip --version`, `fc-match "Maple Mono NF"`, `sdkmanager --version` and `pkg-config --modversion libavcodec`. Git's global helper on this Mac points to `~/.local/share/water-tools/bin/git-credential-manager`.

This Mac runs standalone upstream Nix. The launchd jobs `org.nixos.darwin-store` and `org.nixos.nix-daemon` mount the encrypted store and start the daemon from `/nix/var/nix/profiles/default`. The user profile above is independent of the system profile. Check the daemon with `nix store info --store daemon`. The separate nix-darwin configuration still targets Determinate Nix and is inactive. Review it before any system-wide switch.

## Project toolchains

Rust belongs to each repository's Nix flake. Review the flake and `.envrc` before using `direnv allow` in a new checkout. Interactive zsh activates the environment on entry and restores the previous environment on exit. For scripts, use `direnv exec . cargo build` or `nix develop -c cargo build` from the repository. Use the WikiGems shell for Solana and Anchor. Tincan includes the wasm32-unknown-unknown and wasm32-wasip2 targets.

For a Rust command outside a repository, use `nix shell nixpkgs#cargo nixpkgs#rustc` for a temporary shell.
