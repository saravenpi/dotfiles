{ config, lib, pkgs, ... }:
let
  repo = ../.;
  checkout = "${config.home.homeDirectory}/.dotfiles";
  linuxOnly = [ "foot" "hypr" "mako" "niri" "sway" "waybar" "widgets" ];
  alwaysShared = [ ".config" ".config/kit" ".config/qutebrowser" ".local" ".local/bin" ".local/share" ];

  packages = lib.attrNames (lib.filterAttrs
    (name: type: type == "directory"
      && !lib.hasPrefix "." name
      && name != "nix"
      && !(pkgs.stdenv.hostPlatform.isDarwin && lib.elem name linuxOnly))
    (builtins.readDir repo));

  join = rel: name: if rel == "" then name else "${rel}/${name}";

  childrenOf = rel: lib.concatMap
    (pkg:
      let dir = "${repo}/${pkg}/${rel}"; in
      lib.optionals (builtins.pathExists dir && builtins.readFileType dir == "directory")
        (lib.mapAttrsToList (name: type: { inherit pkg name type; }) (builtins.readDir dir)))
    packages;

  walk = rel: lib.concatLists (lib.mapAttrsToList
    (name: owners:
      let path = join rel name; in
      if lib.length owners > 1 || lib.elem path alwaysShared
      then walk path
      else [ (lib.nameValuePair path {
        source = config.lib.file.mkOutOfStoreSymlink "${checkout}/${(lib.head owners).pkg}/${path}";
      }) ])
    (lib.groupBy (child: child.name) (childrenOf rel)));
  fonts = "fonts/.local/share/fonts";
  macFonts = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin (lib.mapAttrs'
    (name: _: lib.nameValuePair "Library/Fonts/${name}" {
      source = config.lib.file.mkOutOfStoreSymlink "${checkout}/${fonts}/${name}";
    })
    (builtins.readDir "${repo}/${fonts}"));
  # qutebrowser reads config.py from ~/.qutebrowser on macOS and from
  # ~/.config/qutebrowser everywhere else, so each file of the package is linked
  # twice there. The directory itself stays real: qutebrowser writes its
  # bookmarks and quickmarks next to the config.
  qutebrowserFiles = builtins.readDir "${repo}/qutebrowser/.config/qutebrowser";
  macQutebrowser = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin (lib.mapAttrs'
    (name: _: lib.nameValuePair ".qutebrowser/${name}" {
      source = config.lib.file.mkOutOfStoreSymlink "${checkout}/qutebrowser/.config/qutebrowser/${name}";
    })
    qutebrowserFiles);
in
{
  home.file = lib.listToAttrs (walk "") // macFonts // macQutebrowser;
}
