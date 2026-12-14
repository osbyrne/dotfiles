{
  username,
  ...
}:
{
  imports = [
    ./home.nix
  ];

  home.homeDirectory = "/home/${username}";

  programs = {
    bash.enable = true;

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      initContent = ''
        if command -v ray >/dev/null 2>&1; then
          source <(ray completions zsh) 2>/dev/null || true
        fi
      '';
    };

    starship.enable = true;
  };
}
