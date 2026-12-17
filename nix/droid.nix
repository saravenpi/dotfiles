{ pkgs, ... }:
{
  environment.packages = with pkgs; [
    act
    bash-language-server
    bun
    cargo
    clang-tools
    clippy
    cmake
    curl
    delta
    diffutils
    findutils
    git
    gitu
    gnugrep
    gnused
    gnutar
    go
    go-tools
    gopls
    gzip
    hostname
    jdk21
    just
    lefthook
    lua5_5
    lua-language-server
    man
    meson
    nixd
    nixfmt-rfc-style
    nodejs_26
    openssh
    pipx
    procps
    python314
    rust-analyzer
    rustc
    rustfmt
    shellcheck
    shfmt
    stylua
    svelte-language-server
    taplo
    tree-sitter
    typescript-language-server
    unzip
    vscode-langservers-extracted
    wgsl-analyzer
    which
    xz
    yaml-language-server
    yq-go
    zsh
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
