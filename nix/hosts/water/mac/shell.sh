# Load after version managers so the pinned tools take precedence.
water="$HOME/.local/share/water-tools"
if [ -d "$water/bin" ]; then
  case "$PATH" in "$water/bin"*) ;; *) export PATH="$water/bin:$PATH" ;; esac
  export ANDROID_HOME="$water/android-sdk"
  export FONTCONFIG_FILE="$water/fonts.conf"
  export FFMPEG_DIR="$water"
  case "${PKG_CONFIG_PATH:-}" in "$water/lib/pkgconfig"*) ;; *) export PKG_CONFIG_PATH="$water/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" ;; esac
  case "${MANPATH:-}" in "$water/share/man"*) ;; *) export MANPATH="$water/share/man:${MANPATH:-}" ;; esac
fi
unset water

# Activate reviewed project environments only in interactive zsh sessions.
if [ -n "${ZSH_VERSION:-}" ] && [[ -o interactive ]] && [ -x "$HOME/.local/share/water-tools/bin/direnv" ]; then
  eval "$("$HOME/.local/share/water-tools/bin/direnv" hook zsh)"
fi
