{ pkgs, ... }:
{
  environment.packages = with pkgs; [
    curl
    diffutils
    findutils
    gnugrep
    gnused
    gnutar
    gzip
    hostname
    man
    openssh
    procps
    unzip
    which
    xz
  ];

  environment.etcBackupExtension = ".bak";

  system.stateVersion = "24.05";

  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  time.timeZone = "Europe/Paris";

  user.shell = "${pkgs.zsh}/bin/zsh";

  home-manager = {
    backupFileExtension = "hm-backup";
    useGlobalPkgs = true;
    config = ./home.nix;
  };
}
