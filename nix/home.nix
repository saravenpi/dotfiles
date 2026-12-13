{ lib, pkgs, ... }:
let
  fusibleVersion = "2.5.5";
  fusibleBuilds = {
    aarch64-darwin = { target = "darwin_arm64"; hash = "sha256-wjbmYmqWVERxInkOJwLBeyJEms5EBWtjcv2EkoRTJ5Q="; };
    x86_64-linux = { target = "linux_amd64"; hash = "sha256-bIi+O95y4MpmcUursyulU/b8adWXY/K7OYv3bJw15ws="; };
  };
  fusibleBuild = fusibleBuilds.${pkgs.stdenv.hostPlatform.system} or null;
  fusible = pkgs.stdenv.mkDerivation {
    pname = "fusible";
    version = fusibleVersion;
    src = pkgs.fetchurl {
      url = "https://github.com/FacileStudio/Fusible/releases/download/v${fusibleVersion}/fusible_${fusibleVersion}_${fusibleBuild.target}.tar.gz";
      inherit (fusibleBuild) hash;
    };
    sourceRoot = ".";
    nativeBuildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.autoPatchelfHook ];
    installPhase = ''
      runHook preInstall
      install -Dm755 fusible $out/bin/fusible
      runHook postInstall
    '';
  };
in
{
  imports = [ ./links.nix ];

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    act
    bun
    bash-language-server
    cargo
    clang-tools
    clippy
    cmake
    csvlens
    delta
    fd
    fzf
    gh
    git
    gitu
    glow
    go
    go-tools
    gopls
    gum
    imagemagick
    jdk21
    just
    lefthook
    lua5_5
    lua-language-server
    meson
    mise
    neovim
    nixd
    nixfmt-rfc-style
    nodejs_26
    pandoc
    pipx
    python314
    ripgrep
    rust-analyzer
    rustc
    rustfmt
    shellcheck
    shfmt
    stylua
    svelte-language-server
    taplo
    tmux
    tokei
    tree-sitter
    typescript-language-server
    typst
    vhs
    vscode-langservers-extracted
    wgsl-analyzer
    yaml-language-server
    yazi
    yq-go
    zoxide
    zsh
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ mas ]
  ++ lib.optionals (fusibleBuild != null) [ fusible ];
}
