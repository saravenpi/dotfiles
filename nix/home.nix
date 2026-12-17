{ lib, pkgs, ... }:
{
  imports = [ ./links.nix ];

  home.stateVersion = "26.11";

  home.packages = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.mas ];
}
