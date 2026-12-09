{ ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "fangafunk" ];
  };

  nix.gc = {
    automatic = true;
    interval = [ { Weekday = 7; Hour = 3; Minute = 15; } ];
    options = "--delete-older-than 14d";
  };

  nix.optimise.automatic = true;

  system.stateVersion = 7;
  system.primaryUser = "fangafunk";

  networking.hostName = "lucy";
  networking.computerName = "lucy";
  networking.localHostName = "lucy";

  time.timeZone = "Europe/Paris";

  users.users.fangafunk = {
    home = "/Users/fangafunk";
    shell = "/bin/zsh";
  };

  homebrew.enable = true;
}
