;;; -*- lexical-binding: t; -*-

;; .Emacs --- Personal Emacs Configuration
;;; Commentary:
;; Optimized and modular Emacs configuration
;; Author: mgch
;; Created: 2025

;;; Code:

;; Suppress deprecated cl package warnings
(setq byte-compile-warnings '(not cl-functions obsolete))
(setq warning-suppress-log-types '((package reinitialization) (cl)))
(setq warning-suppress-types '((package reinitialization) (cl)))
;; Flymake가 Wait에 오래 걸리는 것을 줄이기 위함
(setq flymake-no-changes-timeout 1.0
      flymake-start-on-flymake-mode t
      flymake-start-on-save-buffer nil)

;; ============================================================================
;; PACKAGE MANAGEMENT
;; ============================================================================

;; Initialize package system
(require 'package)
(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")
        ("melpa-stable" . "https://stable.melpa.org/packages/")))
(package-initialize)

(require 'use-package)
(setq use-package-always-ensure nil)

;; ============================================================================
;; SYSTEM CONFIGURATION
;; ============================================================================

;; Platform-specific settings
(defvar choo/is-windows (string-equal system-type "windows-nt"))
(defvar choo/is-unix (not choo/is-windows))

;; Set home directory and paths
(defvar choo/home-directory
  (if choo/is-windows
      "c:/Users/mingy"
    (getenv "HOME")))


;; Unix-specific path setup
(when choo/is-unix
  (add-to-list 'exec-path (expand-file-name "~/.cargo/bin"))
  (add-to-list 'exec-path (expand-file-name "~/.local/bin"))
  (add-to-list 'exec-path (expand-file-name "~/.ghcup/bin"))
  (add-to-list 'load-path (expand-file-name "~/.opam/default/share/emacs/site-lisp")))

;; ============================================================================
;; BASIC SETTINGS
;; ============================================================================

;; Essential libraries
(require 'cl-lib)
(require 'whitespace)

;; UI Settings
(setq-default
      inhibit-startup-message t
      initial-scratch-message ""
      display-line-numbers t
      column-number-mode t
      indent-tabs-mode nil
      tab-width 2
      tab-always-indent 'complete
      require-final-newline t
      make-backup-files nil
      ring-bell-function 'ignore
      show-paren-style 'parenthesis
      scroll-preserve-screen-position 'always
      resize-mini-windows nil
      message-log-max nil
      font-lock-maximum-decoration t)

;; Whitespace configuration
(setq whitespace-style '(face tabs tab-mark))
(set-face-attribute 'whitespace-tab nil
                    :foreground "grey"
                    :background nil
                    :weight 'thin)

;; Enable useful modes
(global-prettify-symbols-mode t)
(global-whitespace-mode t)

;; Disable unwanted UI elements
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(when (fboundp 'tooltip-mode) (tooltip-mode -1))

;; Enable useful modes
(display-time-mode t)
(display-battery-mode t)

;; Set both default and initial frames
(setq default-frame-alist '((width . 120) (height .40)))
(setq initial-frame-alist '((width . 120) (height .40)))

;; Cursor
(set-face-attribute 'cursor nil :background "red3")

;; Clean up messages buffer
(when (get-buffer "*Messages*")
  (kill-buffer "*Messages*"))


;; Dird
(require 'ls-lisp)
(setq ls-lisp-use-insert-directory-program nil)
(setq ls-lisp-dirs-first t)
(setq ls-lisp-ignore-case nil)
(setq dired-listing-switches "-alh --group-directories-first")

;; ============================================================================
;; UTILITY PACKAGES
;; ============================================================================

;; Transpose frame
(use-package transpose-frame
  :bind ("C-x t" . transpose-frame))

;; Dotenv mode
(use-package dotenv-mode)

;; EditorConfig
(use-package editorconfig
  :config
  (editorconfig-mode 1))

;; Helm
(use-package helm
  :config
  (helm-mode 1)
  :bind (("M-x" . helm-M-x)))

;; VTerm
(use-package vterm
  :bind ("C-x v" . vterm)
  :config
  (setq vterm-max-scrollback 10000)
  (setq vterm-shell (or (executable-find "bash") shell-file-name)))

;; Neotree
(use-package neotree
  :config
  (setq neo-smart-open t
        neo-window-width 30)
  :bind ("C-x n" . neotree-toggle))

;; ============================================================================
;; ORG MODE CONFIGURATION (Unix only)
;; ============================================================================

(when choo/is-unix
  (defvar choo/org-roam-directory (concat choo/home-directory "/Documents/org-roam"))

  ;; Org bullets
  (use-package org-bullets
    :hook (org-mode . org-bullets-mode))

  ;; Org Babel languages
  (use-package ob-rust)
  (use-package ob-typescript)

  ;; Org Roam
  (use-package org-roam
    :config
    (setq org-roam-directory (file-truename choo/org-roam-directory)
          org-agenda-files (list choo/org-roam-directory))
    (org-roam-db-autosync-mode)
    :bind (("C-c n f" . org-roam-node-find)
           ("C-c n i" . org-roam-node-insert)))

  ;; Org mode configuration
  (with-eval-after-load 'org
    (setq org-startup-folded 'content
          org-startup-indented t
          org-hide-emphasis-markers t
          org-log-done 'time
          org-todo-keywords '((sequence "TODO" "DOING" "BLOCKED" "DONE"))
          org-confirm-babel-evaluate nil)

    ;; Babel languages
    (org-babel-do-load-languages
     'org-babel-load-languages
     '((python . t)
       (js . t)
       (rust . t)
       (haskell . t)
       (ocaml . t)))

    ;; Org mode hooks
    (add-hook 'org-mode-hook
              (lambda ()
                (display-line-numbers-mode 0)
                (visual-line-mode t)
                (local-set-key (kbd "C-c a") 'org-agenda)))))

;; ============================================================================
;; PROGRAMMING LANGUAGES
;; ============================================================================

;; Common Lisp (SBCL + SLIME)
(let ((slime-helper (expand-file-name "~/quicklisp/slime-helper.el")))
  (when (file-exists-p slime-helper)
    (load slime-helper)))
(setq inferior-lisp-program "rlwrap sbcl")

;; Haskell
(use-package haskell-mode
  :init
  ;; Do this before the mode is activated: its interactive GHCi hook can
  ;; synchronously start project work while LSP is starting.
  (remove-hook 'haskell-mode-hook #'interactive-haskell-mode)
  :config
  ;; haskell-mode의 자체 flymake backend를 제거 (LSP와 충돌 방지)
  (setq haskell-process-type 'ghci)   ; 필요하면 유지
  :hook
  (haskell-mode . (lambda ()
                    ;; legacy flymake backend 제거
                    (setq-local flymake-diagnostic-functions
                                (remq 'haskell-flymake-init
                                      (remq 'flymake-proc-legacy-flymake
                                            flymake-diagnostic-functions))))))

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :init
  ;; 성능 설정 (필수에 가깝습니다)
  (setq gc-cons-threshold (* 100 1024 1024)   ; 100MB
        read-process-output-max (* 1024 1024) ; 1MB
        lsp-idle-delay 0.5
        ;; Let HLS track its workspace itself.  Recursive Emacs file watches
        ;; prompt for large Haskell projects and can make opening one slow.
        lsp-enable-file-watchers nil
        ;; Keep HLS diagnostics per file; project-wide checking can monopolize
        ;; both HLS and Emacs while a Haskell buffer is opening.
        lsp-haskell-check-project nil)
  :config
  (setq lsp-enable-snippet t
        lsp-completion-enable t
        lsp-format-on-save nil          ; 아래에서 제어
        lsp-diagnostics-provider :flymake
        lsp-headerline-breadcrumb-enable t
        lsp-modeline-diagnostics-enable t
        ;; Haskell 관련
        lsp-haskell-plugin-ghcide-completions-config-auto-extend-on t)
  :hook
  ((haskell-mode . lsp-deferred)
   (lsp-mode . (lambda ()
                 ;; 포맷은 필요할 때만 (중복 제거)
                 (when (derived-mode-p 'haskell-mode)
                   (add-hook 'before-save-hook #'lsp-format-buffer nil t))))))

(use-package lsp-haskell
  :after (haskell-mode lsp-mode)
  :config
  (setq lsp-haskell-server-path
        (or (executable-find "haskell-language-server-wrapper")
            (expand-file-name "~/.ghcup/bin/haskell-language-server-wrapper")))
  ;; 서버가 느리게 뜨는 경우를 대비한 타임아웃 완화 (선택)
  (setq lsp-response-timeout 30))


;; OCaml
(let ((warning-inhibit-types '((files missing-lexbind-cookie))))
  (use-package dune))
(use-package ocamlformat)
(use-package ocp-indent)
(use-package opam)

;; Zig
(use-package zig-mode)

;; Rust
(use-package rust-mode)

;; Erlang & Elixir
(use-package erlang)
(use-package alchemist)

(use-package elixir-mode
  :config
  (setq lsp-elixir-enable-inlay-hints t)
  :hook ((elixir-mode . eglot-ensure)
         (elixir-mode . (lambda () (add-hook 'before-save-hook 'elixir-format nil t)))))

(use-package eglot
  :config
  (add-to-list 'eglot-server-programs '(elixir-mode "~/.nix-profile/bin/elixir-ls")))

;; Nix
(use-package nix-mode)

;; ============================================================================
;; HOOKS AND MINOR CONFIGURATIONS
;; ============================================================================

;; Disable line numbers for specific modes
(dolist (mode '(term-mode-hook eshell-mode-hook dired-mode-hook vterm-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

;; Setup Eshell
(use-package eshell
  :bind ("C-x e" . eshell))

(setq eshell-prompt-function
      (lambda ()
        (concat
         (propertize (format-time-string "%H:%M" (current-time))
                     'face '(:foreground "cyan"))
         " "
         (propertize (abbreviate-file-name (eshell/pwd))
                     'face '(:foreground "yellow" :weight bold))
         "\n"
         (propertize "λ " 'face '(:foreground "green"))
         )))

(setq eshell-prompt-regexp "^λ ")

;; Cleanup before saving
(add-hook 'before-save-hook
          (lambda ()
            (whitespace-cleanup)
            (delete-trailing-whitespace)))

;; Helper function for window setup (commented out by default)
(defun setup-initial-windows ()
  "Split the window and open eshell in the bottom window."
  (interactive)
  (split-window-below)
  (other-window 1)
  (eshell)
  (other-window 1))

;; (add-hook 'after-init-hook 'setup-initial-windows)

;; ============================================================================
;; HELPER FUNCTIONS
;; ============================================================================

(defun split-window-below-and-move ()
  "Split the window below and move the cursor to the new window."
  (interactive)
  (split-window-below)
  (balance-windows)
  (other-window 1))

(defun split-window-right-and-move ()
  "Split the window right and move the cursor to the new window."
  (interactive)
  (split-window-right)
  (balance-windows)
  (other-window 1))

(defun search-and-replace-current-word ()
  "Search for the current word and initiate a query-replace."
  (interactive)
  (let ((current-word (thing-at-point 'word)))
    (if current-word
        (progn
          (isearch-yank-string current-word)
          (isearch-exit)
          (query-replace current-word (read-string (format "Replace %s with: " current-word))))
      (message "No word at point."))))

(defun replace-current-word-everywhere ()
  "Replace all instances of the current word in the buffer."
  (interactive)
  (let ((current-word (thing-at-point 'word)))
    (if current-word
        (let ((replacement (read-string (format "Replace %s with: " current-word))))
          (save-excursion
            (goto-char (point-min))
            (replace-string current-word replacement)))
      (message "No word at point."))))

;; ============================================================================
;; KEYBINDINGS
;; ============================================================================

;; Navigation with recentering
(global-set-key [next] (lambda () (interactive) (scroll-up-command) (recenter)))
(global-set-key [prior] (lambda () (interactive) (scroll-down-command) (recenter)))
(global-set-key (kbd "C-n") (lambda () (interactive) (next-line) (recenter)))
(global-set-key (kbd "C-p") (lambda () (interactive) (previous-line) (recenter)))

;; Tab management
(global-set-key (kbd "M-=") 'tab-bar-new-to)
(global-set-key (kbd "M--") 'tab-bar-close-tab)

;; Custom functions
(global-set-key (kbd "C-c r") 'search-and-replace-current-word)
(global-set-key (kbd "C-c a") 'replace-current-word-everywhere)

;; Window management
(global-set-key (kbd "C-x 2") 'split-window-below-and-move)
(global-set-key (kbd "C-x 3") 'split-window-right-and-move)

;; Backspace behavior
(global-set-key (kbd "C-h") 'delete-backward-char)
(define-key minibuffer-local-map (kbd "C-h") 'delete-backward-char)

;; Smartparens (if available)
(when (fboundp 'sp-backward-unwrap-sexp)
  (global-set-key (kbd "M-[ I") 'sp-backward-unwrap-sexp)
  (global-set-key (kbd "M-[ O") 'sp-backward-unwrap-sexp))

;; ============================================================================
;; CUSTOM VARIABLES (Auto-generated)
;; ============================================================================

(setq custom-file (locate-user-emacs-file "custom.el"))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(column-number-mode t)
 '(custom-enabled-themes '(leuven-dark))
 '(display-battery-mode t)
 '(display-time-mode t)
 '(package-selected-packages
   '(alchemist dotenv-mode dune erlang haskell-mode helm lsp-haskell
               multiple-cursors neotree nix-mode ob-rust ob-typescript
               ocamlformat ocp-indent opam org-bullets org-roam
               rust-mode transpose-frame vterm zig-mode))
 '(tool-bar-mode nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "JetBrainsMono Nerd Font" :foundry "JB" :slant normal :weight regular :height 130 :width normal)))))

(load custom-file 'noerror 'nomessage)

;; ============================================================================
;; Multiple Cursor
;; ============================================================================


(require 'multiple-cursors)
(global-set-key (kbd "C-c C-n") #'mc/mark-next-like-this)
(global-set-key (kbd "C-c C-p") #'mc/mark-previous-like-this)
