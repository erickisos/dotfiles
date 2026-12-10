;;; init.el -*- lexical-binding: t; -*-
;;
;; Copyright (C) 2026 Erick G. Islas Osuna
;;
;; Author: Erick G. Islas Osuna <erick@tliwaka.com.mx>
;; Maintainer: Erick G. Islas Osuna <erick@tliwaka.com.mx>
;; Created: December 01, 2026
;; Modified: December 01, 2026
;; Version: 0.0.1
;; Homepage: https://github.com/erickisos/dotfiles
;; Package-Requires: ((emacs "30.1"))
;;
;; This file is not part of GNU Emacs.
;;
;;; Commentary:
;;
;;  Minimal profile: java, python, markdown, html, tsx, css, gradle.
;;  Launch with: emacs --init-directory ~/.dotfiles/emacs
;;
;;; Code:

;;;; Packages

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(setq use-package-always-ensure t)
;; (setq use-package-compute-statistics t) ; then M-x use-package-report

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

;;;; Basics

(setq inhibit-startup-message t
      ring-bell-function #'ignore
      make-backup-files nil
      display-line-numbers-type 'relative)

;; Built-in line numbers (replaces the old linum), in code, markdown and conf files.
(dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
  (add-hook hook #'display-line-numbers-mode))

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq initial-scratch-message
                  (format ";; Loaded in %s, %d packages\n\n"
                          (emacs-init-time) (length package-activated-list)))
            (with-current-buffer "*scratch*"
              (erase-buffer)
              (insert initial-scratch-message))))

;; Minibuffer completion: vertico, shown in a centered child frame (GUI only).
(use-package vertico
  :hook (emacs-startup . vertico-mode)
  :custom (vertico-cycle t))

(use-package vertico-posframe
  :after vertico
  :custom
  (vertico-posframe-poshandler #'posframe-poshandler-frame-center)
  (vertico-posframe-width 150)
  (vertico-posframe-border-width 2)
  :config (vertico-posframe-mode 1))

;;;; Evil + SPC leader (Doom-style)

(defun my/find-file-in-init-dir ()
  "Find a file in `user-emacs-directory', defaulting to init.el."
  (interactive)
  (let ((init (expand-file-name "init.el" user-emacs-directory)))
    (find-file (read-file-name "Find config file: " user-emacs-directory init t init))))

(defvar-keymap my/leader-map
  :doc "Doom-style SPC leader keymap."
  "."   #'find-file
  "f P" #'my/find-file-in-init-dir
  "b b" #'switch-to-buffer
  "b i" #'ibuffer
  "b n" #'next-buffer
  "b p" #'previous-buffer
  "b k" #'kill-current-buffer
  "p f" #'projectile-find-file
  "p F" #'my/find-file-in-other-project
  "p p" #'projectile-switch-project
  "o t" #'ghostel
  "g g" #'magit-status
  "c a" #'eglot-code-actions
  "c r" #'eglot-rename
  "c f" #'eglot-format
  "u"   #'undo-tree-visualize)

(use-package evil
  :init
  (setq evil-want-C-u-scroll t
        evil-want-keybinding nil        ; required by evil-collection
        evil-disable-insert-state-bindings t ; Emacs keys (C-a, C-e, ...) in insert
        evil-undo-system 'undo-tree)
  :hook (emacs-startup . evil-mode)
  :config
  ;; SPC w v / s / h j k l / C-o ... = the stock evil window map, as in Doom.
  (keymap-set my/leader-map "w" evil-window-map)
  ;; Eglot feeds xref, so these work with any LSP server.
  (evil-global-set-key 'normal "gr" #'xref-find-references)
  (evil-global-set-key 'normal "gI" #'eglot-find-implementation)
  (evil-global-set-key 'normal "K" #'eldoc-box-help-at-point)
  (evil-global-set-key 'normal "]d" #'diff-hl-next-hunk)
  (evil-global-set-key 'normal "[d" #'diff-hl-previous-hunk)
  (evil-global-set-key 'normal "]b" #'next-buffer)
  (evil-global-set-key 'normal "[b" #'previous-buffer)
  (keymap-set my/leader-map "c D" #'xref-find-references)
  ;; Emulation-level map so SPC beats mode maps (magit, special-mode, ...).
  (dolist (state '(normal visual motion))
    (evil-define-key* state my/leader-override-map (kbd "SPC") my/leader-map)))

(defvar my/leader-override-mode t)
(defvar my/leader-override-map (make-sparse-keymap))
(add-to-list 'emulation-mode-map-alists
             `((my/leader-override-mode . ,my/leader-override-map)))

(use-package which-key
  :ensure nil                           ; built in since Emacs 30
  :hook (emacs-startup . which-key-mode)
  :custom (which-key-idle-delay 0.4)
  :config
  (which-key-add-key-based-replacements
    "SPC p" "project" "SPC w" "window" "SPC o" "open"
    "SPC g" "git" "SPC c" "code" "SPC f" "file" "SPC b" "buffer"))

(use-package undo-tree
  :hook (emacs-startup . global-undo-tree-mode)
  :custom
  ;; Keep history files out of project directories.
  (undo-tree-history-directory-alist
   `(("." . ,(expand-file-name "undo-tree" user-emacs-directory)))))

;;;; Projects, git, terminal

(use-package projectile
  :commands (projectile-find-file projectile-switch-project)
  :custom
  (projectile-project-search-path
   '(("~/Documents" . 1) ("~/Documents/Github" . 1) ("~/OpenSource" . 1)))
  :config
  ;; Multi-module Gradle: the topmost settings.gradle(.kts) is the root.
  (dolist (f '("settings.gradle" "settings.gradle.kts"))
    (add-to-list 'projectile-project-root-files-bottom-up f))
  (projectile-mode 1))

(defun my/find-file-in-other-project ()
  "Pick a discovered project, then find a file in it."
  (interactive)
  (let ((projectile-switch-project-action #'projectile-find-file))
    (projectile-switch-project)))

(use-package magit
  :commands magit-status)

;; evil-magit was merged into evil-collection; load only the magit bindings.
(use-package evil-collection
  :after (evil magit)
  :config
  (evil-collection-init 'magit)
  ;; Refresh on gz so gr stays "find references" everywhere.
  (evil-define-key* '(normal visual) magit-mode-map
    "gz" #'magit-refresh
    "gr" nil))

;; Git change indicators in the fringe (added/modified/removed), kept in sync with magit.
(use-package diff-hl
  :hook ((prog-mode text-mode) . diff-hl-mode)
  :hook (magit-pre-refresh . diff-hl-magit-pre-refresh)
  :hook (magit-post-refresh . diff-hl-magit-post-refresh))

(use-package ghostel
  :commands ghostel)

;;;; Look

(use-package catppuccin-theme
  :custom (catppuccin-flavor 'mocha)
  :config (load-theme 'catppuccin :no-confirm))

(use-package doom-modeline
  :hook (emacs-startup . doom-modeline-mode)
  :custom
  (doom-modeline-height 24)
  (doom-modeline-lsp t)                 ; eglot state/progress segment
  (doom-modeline-buffer-file-name-style 'relative-from-project)
  (doom-modeline-position-column-line-format nil)
  (doom-modeline-buffer-encoding nil)
  (doom-modeline-enable-buffer-pos t)
  (doom-modeline-lsp-icon t))

;;;; Languages: tree-sitter modes

(setq treesit-font-lock-level 4
      treesit-auto-install-grammar 'ask
      treesit-language-source-alist
      '((java "https://github.com/tree-sitter/tree-sitter-java")
        (python "https://github.com/tree-sitter/tree-sitter-python")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (json "https://github.com/tree-sitter/tree-sitter-json")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript"
                    "master" "src")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript"
                    "master" "typescript/src")
        (bash "https://github.com/tree-sitter/tree-sitter-bash")
        (yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml")
        (toml "https://github.com/tree-sitter-grammars/tree-sitter-toml")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript"
             "master" "tsx/src")))

(setq major-mode-remap-alist
      '((java-mode . java-ts-mode)
        (python-mode . python-ts-mode)
        (css-mode . css-ts-mode)
        (mhtml-mode . html-ts-mode)
        (js-mode . js-ts-mode)
        (js-json-mode . json-ts-mode)
        (sh-mode . bash-ts-mode)
        (yaml-mode . yaml-ts-mode)
        (conf-toml-mode . toml-ts-mode)))

(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'auto-mode-alist '("\\.html?\\'" . html-ts-mode))
(add-to-list 'auto-mode-alist '("\\.gradle\\'" . groovy-mode))
(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.ya?ml\\'" . yaml-ts-mode))
(add-to-list 'auto-mode-alist '("\\(\\.toml\\|uv\\.lock\\)\\'" . toml-ts-mode)) ; pyproject, uv

(use-package markdown-mode
  :mode ("\\.md\\'" . markdown-mode))

(use-package groovy-mode
  :mode "\\.gradle\\'")

;;;; LSP (eglot, built in) + completion

(use-package eglot
  :ensure nil
  :hook ((java-ts-mode python-ts-mode tsx-ts-mode css-ts-mode html-ts-mode
          js-ts-mode typescript-ts-mode json-ts-mode bash-ts-mode yaml-ts-mode
          sql-mode)
         . eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0 :format short))
  :config
  ;; Eglot has no default for html-ts-mode.
  ;; Needs: npm i -g vscode-langservers-extracted
  (add-to-list 'eglot-server-programs
               '(html-ts-mode . ("vscode-html-language-server" "--stdio")))
  ;; sqls has no eglot default; connections are configured per project (README).
  (add-to-list 'eglot-server-programs '(sql-mode . ("sqls"))))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package corfu
  :hook (prog-mode . corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 2)
  ;; As in Doom's corfu module:
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  (corfu-count 16)
  (corfu-max-width 120)
  (corfu-on-exact-match nil)
  (corfu-quit-at-boundary nil)          ; keep going across orderless spaces
  (corfu-quit-no-match nil)
  :config
  (add-hook 'evil-insert-state-exit-hook #'corfu-quit))

;; Extra completion sources next to eglot's: file paths and words from other
;; open buffers (Doom's cape + dabbrev setup).
(use-package cape
  :init
  (setq cape-dabbrev-check-other-buffers t)
  (add-hook 'prog-mode-hook
            (lambda () (add-hook 'completion-at-point-functions #'cape-file -10 t)))
  (dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
    (add-hook hook
              (lambda () (add-hook 'completion-at-point-functions #'cape-dabbrev 20 t))))
  ;; In LSP-managed buffers, drop the dabbrev guesses so only real symbols show.
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (bound-and-true-p eglot--managed-mode)
                (remove-hook 'completion-at-point-functions #'cape-dabbrev t))))
  ;; Let eglot's results merge with the sources above instead of replacing them.
  (with-eval-after-load 'eglot
    (advice-add #'eglot-completion-at-point :around #'cape-wrap-nonexclusive)))

;; Docs/signatures (eldoc) in a child frame instead of the echo area.
(use-package eldoc-box
  :hook (eglot-managed-mode . eldoc-box-hover-mode)
  :commands eldoc-box-help-at-point)

(provide 'init)
;;; init.el ends here
