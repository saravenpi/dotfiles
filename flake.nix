{
  description = "saravenpi's packages for macOS, Linux and Android, managed with Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = { nixpkgs, nix-darwin, home-manager, nix-on-droid, ... }:
    let
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      envOr = name: fallback:
        let value = builtins.getEnv name; in if value == "" then fallback else value;
      user = envOr "USER" "fangafunk";
      home = system:
        envOr "HOME" (if nixpkgs.lib.hasSuffix "darwin" system then "/Users/${user}" else "/home/${user}");
      standalone = system: home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        modules = [
          ./nix/home.nix
          {
            home.username = user;
            home.homeDirectory = home system;
            programs.home-manager.enable = true;
          }
        ];
      };
    in {
      devShells = nixpkgs.lib.genAttrs systems (system:
        let pkgs = nixpkgs.legacyPackages.${system}; in {
          default = pkgs.mkShell {
            packages = with pkgs; [ jq shellcheck yq-go ];
          };
        });

      homeConfigurations = nixpkgs.lib.genAttrs systems standalone;

      darwinConfigurations.lucy = nix-darwin.lib.darwinSystem {
        modules = [
          ./nix/darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.users.fangafunk = import ./nix/home.nix;
          }
        ];
      };

      nixOnDroidConfigurations.default = nix-on-droid.lib.nixOnDroidConfiguration {
        pkgs = import nixpkgs { system = "aarch64-linux"; };
        modules = [ ./nix/droid.nix ];
      };
    };
}
