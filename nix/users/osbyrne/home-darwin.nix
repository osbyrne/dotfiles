{
  username,
  ...
}:
{
  imports = [
    ./home.nix
  ];

  home.homeDirectory = "/Users/${username}";

  # Leave zsh unmanaged on macOS for now so your existing ~/.zshrc (Homebrew, bun, nvm, ray, etc.)
  # is preserved. Add `eval "$(direnv hook zsh)"` to ~/.zshrc or enable `programs.zsh` here when ready.
  programs.zsh.enable = false;
}
