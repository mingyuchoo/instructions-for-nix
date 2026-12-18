{ config, pkgs, ... }:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "mgch";
  home.homeDirectory = "/home/mgch";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.11"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # Application
    telegram-desktop

    # AI CLI Tools
    codex
    claude-code
    antigravity-cli

    # C/C++
    clang
    clang-tools
    clojure
    cmake

    # Haskell
    haskell.compiler.ghc9103
    haskell.packages.ghc9103.haskell-language-server
    cabal-install
    ghcid
    hlint
    stack
    stylish-haskell
    haskellPackages.hindent
    haskellPackages.hoogle

    # JavaScript Runtime
    nodejs
    bun

    # Elm
    elmPackages.elm
    elmPackages.elm-format

    # Go
    fzf
    go

    # OCaml
    opam
    ocaml-ng.ocamlPackages_5_5.ocaml
    ocaml-ng.ocamlPackages_5_5.findlib
    ocaml-ng.ocamlPackages_5_5.dune_3
    ocaml-ng.ocamlPackages_5_5.ocaml-lsp
    ocaml-ng.ocamlPackages_5_5.odoc
    ocaml-ng.ocamlPackages_5_5.ocamlformat
    ocaml-ng.ocamlPackages_5_5.utop

    # Java
    openjdk27

    # Rust
    rustup

    # LISP and Scheme
    chez
    racket
    rlwrap
    sbcl

    # Lean
    elan

    # .NET SDK 11.0
    dotnetCorePackages.sdk_11_0

    # Editor
    emacs-nox
    helix

    # Util
    btop
    direnv
    htop
    ifuse
    inotify-tools
    tmux
    unzip
    wget
    zellij
    zip

    ## for building
    dbus
    git
    glib
    gnumake
    gtk3
    libsoup_3
    librsvg
    openssl
    pkg-config
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/mgch/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "emacs";
    DOTNET_ROOT = "${pkgs.dotnetCorePackages.sdk_11_0}/share/dotnet";
  };

  home.sessionPath = [
    "$HOME/.dotnet/tools"
  ];

  nixpkgs.config = {
    allowUnfree = true;
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Bash
  programs.bash = {
    enable = true;
    shellAliases = {
      df = "df -h";
      ll = "ls -alh";
      la = "ls -A";
      nix-repl = "nix repl --expr 'import <nixpkgs>{}'";
      sbcl = "rlwrap sbcl";
      update = "sudo nixos-rebuild switch";
    };
    initExtra = ''
    test -r "$HOME/.opam/opam-init/init.sh" && . "$HOME/.opam/opam-init/init.sh" > /dev/null 2> /dev/null || true
    '';
  };

  # Yazi
  programs.yazi = {
    enable = true;
    package = pkgs.yazi.override {
      _7zz = pkgs._7zz-rar;  # Support for RAR extraction
    };
  };

  # Java
  programs.java = {
    enable = true;
    package = pkgs.openjdk27;

  };
}
