{
  pkgs,
  self,
  username,
  ...
}:
{
  networking = {
    hostName = "water";
    localHostName = "water";
    computerName = "water";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";

  system = {
    primaryUser = username;
    configurationRevision = self.rev or self.dirtyRev or null;
    # Used for backwards compatibility; check `darwin-rebuild changelog` before changing.
    stateVersion = 6;
  };

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };

  environment.systemPackages = with pkgs; [
    vim
  ];

  services.rayfish.enable = true;

  programs.zsh.promptInit = "PROMPT='%n@%m %1~ %# '";

  home-manager.users.${username} = ../../users/${username}/home-darwin.nix;
}
