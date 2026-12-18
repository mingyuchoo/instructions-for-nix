{ config, pkgs, lib, ... }:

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
    lld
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

    ".emacs".source = ./dotfiles/emacs.el;
  };

  xdg.dataFile."bash-completion/completions/zellij".source =
    pkgs.runCommand "zellij-bash-completion" { nativeBuildInputs = [ pkgs.zellij ]; } ''
      HOME="$TMPDIR" zellij setup --generate-completion bash > "$out"
    '';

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
    enableCompletion = true;
    shellAliases = {
      df = "df -h";
      ll = "ls -alh";
      la = "ls -A";
      nix-repl = "nix repl --expr 'import <nixpkgs>{}'";
      sbcl = "rlwrap sbcl";
      update = "sudo nixos-rebuild switch";
    };
    initExtra = lib.mkMerge [
      (lib.mkOrder 50 ''
        source -- "${pkgs.blesh}/share/blesh/ble.sh" --attach=none
      '')
      (lib.mkOrder 150 ''
        if [[ ''${BLE_VERSION-} ]]; then
          ble-import -d integration/fzf-completion
          ble-import -d integration/fzf-key-bindings
        fi
      '')
      ''
        test -r "$HOME/.opam/opam-init/init.sh" && . "$HOME/.opam/opam-init/init.sh" > /dev/null 2> /dev/null || true
      ''
      (lib.mkOrder 2000 ''
        [[ ! ''${BLE_VERSION-} ]] || ble-attach
      '')
    ];
  };

  programs.readline = {
    enable = true;
    variables = {
      completion-ignore-case = true;
      completion-map-case = true;
      show-all-if-ambiguous = true;
      colored-stats = true;
      colored-completion-prefix = true;
      visible-stats = true;
      mark-symlinked-directories = true;
    };
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = false;
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      command_timeout = 1500;
      c.disabled = false;
      cpp.disabled = false;
      custom = {
        clojure = {
          description = "Clojure CLI version";
          detect_files = [ "deps.edn" "project.clj" "bb.edn" ];
          detect_extensions = [ "clj" "cljs" "cljc" ];
          command = "clojure --version | awk '{ print \"v\" $NF }'";
          symbol = "clj ";
          style = "bold green";
          format = "via [$symbol($output )]($style)";
        };
        racket = {
          description = "Racket version";
          detect_files = [ "info.rkt" ];
          detect_extensions = [ "rkt" "rktl" "scrbl" ];
          command = "racket --version | grep -oE 'v[0-9.]+' | head -n 1";
          symbol = "rkt ";
          style = "bold red";
          format = "via [$symbol($output )]($style)";
        };
        chez = {
          description = "Chez Scheme version";
          detect_extensions = [ "ss" "sls" "sps" "scm" ];
          command = "scheme --version 2>&1 | sed 's/^/v/'";
          symbol = "chez ";
          style = "bold yellow";
          format = "via [$symbol($output )]($style)";
        };
        sbcl = {
          description = "SBCL version";
          detect_extensions = [ "lisp" "asd" ];
          command = "sbcl --version | awk '{ print \"v\" $2 }'";
          symbol = "sbcl ";
          style = "bold cyan";
          format = "via [$symbol($output )]($style)";
        };
        lean = {
          description = "Lean toolchain pinned by lean-toolchain";
          detect_files = [ "lean-toolchain" ];
          command = "sed 's/^.*://' lean-toolchain";
          symbol = "lean ";
          style = "bold blue";
          format = "via [$symbol($output )]($style)";
        };
      };
    };
  };

  # Yazi
  programs.yazi = {
    enable = true;
    package = pkgs.yazi.override {
      _7zz = pkgs._7zz-rar;  # Support for RAR extraction
    };
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-nox;
    extraPackages = epkgs: with epkgs; [
      alchemist
      dotenv-mode
      dune
      elixir-mode
      erlang
      haskell-mode
      helm
      lsp-haskell
      lsp-mode
      multiple-cursors
      neotree
      nix-mode
      ob-rust
      ob-typescript
      ocamlformat
      ocp-indent
      opam
      org-bullets
      org-roam
      rust-mode
      transpose-frame
      vterm
      zig-mode
    ];
  };

  # Java
  programs.java = {
    enable = true;
    package = pkgs.openjdk27;

  };
}
