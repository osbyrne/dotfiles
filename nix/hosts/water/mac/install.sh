#!/bin/sh
set -eu
cd "$(dirname "$0")"
profile="$HOME/.local/share/water-tools"
mkdir -p "$HOME/.local/share"
nix-build . -o "$profile"
rustup toolchain link nix "$profile/rust"
rustup default nix
for app in Hex Tinycast Motrix; do
  codesign --verify --deep --strict "$profile/Applications/$app.app"
  target="/Applications/$app.app"
  if [ ! -e "$target" ] && [ ! -L "$target" ]; then
    ln -s "$profile/Applications/$app.app" "$target"
  fi
done
mkdir -p "$HOME/Library/Fonts"
for font in "$profile"/share/fonts/truetype/*.ttf; do
  target="$HOME/Library/Fonts/${font##*/}"
  if [ ! -e "$target" ] && [ ! -L "$target" ]; then
    ln -s "$font" "$target"
  fi
done
