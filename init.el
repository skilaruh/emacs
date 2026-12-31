;; -*- lexical-binding: t -*-

;; ==========
;; APPEARANCE
;; ==========

;; Set Custom's autogen settings to different location
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror)

;; Package Sources
(require 'package)
(add-to-list 'package-archives
	     '("melpa" . "https://melpa.org/packages/") t)

;; Theme
(use-package doom-themes
  :ensure t
  :custom
  ;; Global Settings (defaults)
  (doom-themes-enable-bold t) ; if nil, bold is universally disabled
  (doom-themes-enable-italic t) ; if nil, italics is universally disabled
  :config
  (load-theme 'doom-1337 t)
  (doom-themes-visual-bell-config)
  (doom-themes-org-config)
  (set-face-background 'cursor "#F7CD7A"))

;; Modeline Setup
(use-package nerd-icons
  :ensure t
  :custom
  (nerd-icons-font-family "SauceCodePro Nerd Font"))

(use-package doom-modeline
  :ensure t
  :config
  (setq doom-modeline-env-version t)
  :init (doom-modeline-mode 1)
  :config (setq doom-modeline-env-python-command
                (lambda () '("uv" "run" "--no-sync" "python" "--version"))))

;; Dashboard
(use-package dashboard
  :ensure t
  :config
  (dashboard-setup-startup-hook))

;; =======================
;; GENERAL EDITOR SETTINGS
;; =======================

;; Emacs Settings
(use-package emacs
  :custom
  (inhibit-startup-screen t)
  (auto-save-default nil)
  (require-final-newline t)
  (use-short-answers t)
  (backup-directory-alist
   `(("." . ,(locate-user-emacs-file "backups"))))
  (display-line-numbers-type 'relative)
  (c-ts-indent-offset 4)
  (text-mode-ispell-word-completion nil) ;; Emacs 30 and newer: Disable Ispell completion function.
  ;; Hide commands in M-x which do not apply to the current mode.  Corfu
  ;; commands are hidden, since they are not used via M-x. This setting is
  ;; useful beyond Corfu.
  (read-extended-command-predicate #'command-completion-default-include-p)
  :init
  (setq-default tab-always-indent nil
                indent-tabs-mode nil
                c-basic-offset 4)
  :config
  (electric-pair-mode)
  (global-display-line-numbers-mode)
  (which-key-mode))


;; ========
;; PACKAGES
;; ========

;; Orderless
(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (orderless-matching-styles '(orderless-literal orderless-regexp orderless-prefixes))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil) ;; Disable defaults, use our settings
  (completion-pcm-leading-wildcard t)) ;; Emacs 31: partial-completion behaves like substring


;; Vertico
(use-package vertico
  :ensure t
  :custom
  (vertico-resize nil)
  (vertico-cycle t)
  :init
  (vertico-mode)
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word)))


;; Corfu
(use-package corfu
  :ensure t
  :init
  (global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-trigger ".")
  (corfu-quit-no-match 'separator)
  :config
  (keymap-unset corfu-map "RET"))


;; Treesitter
(use-package treesit
  :config
  (setopt treesit-enabled-modes t
          treesit-auto-install-grammar 'ask)
  (setq treesit-font-lock-level 4))


;; Flycheck
(use-package flycheck
  :ensure t
  :defer t)


;; LSP
(use-package lsp-mode
  :ensure t
  :init
  (setq lsp-keymap-prefix "C-c l")
  :hook
  ((c-mode c-ts-mode c++-mode c++-ts-mode python-base-mode) . lsp-deferred)
  (lsp-mode . lsp-enable-which-key-integration)
  :custom
  (lsp-python-ty-clients-server-command '("uv" "run" "--no-sync" "ty" "server"))
  (lsp-ruff-server-command '("uv" "run" "--no-sync" "ruff" "server"))
  (lsp-ruff-multi-root nil)
  (lsp-completion-provider :none)
  (lsp-enable-snippet nil)
  (lsp-diagnostics-provider :flycheck)
  (lsp-enable-indentation nil)
  (lsp-enable-on-type-formatting nil)
  (lsp-headerline-breadcrumb-enable nil)
  :commands lsp lsp-deferred)


;; Git Interface
(use-package magit
  :ensure t
  :defer t
  :init
  (setq magit-define-global-key-bindings 'recommended))


;; Inline Diffs
(use-package diff-hl
  :ensure t
  :config
  (global-diff-hl-mode)
  (diff-hl-flydiff-mode t)
  (add-hook 'magit-post-refresh-hook 'diff-hl-magit-post-refresh))


;; Org Mode
(use-package org
  :ensure nil
  :defer t
  :hook (org-babel-after-execute . org-link-preview-refresh)
  :custom
  (org-src-preserve-indentation nil)
  (org-src-window-setup 'current-window)
  (org-babel-C-compiler "clang")
  (org-babel-C++-compiler "clang++")
  (org-babel-python-command "uv run python")
  :config
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (C . t)
     (python . t)
     (shell . t)))
  (add-to-list 'org-structure-template-alist
               '("sc" . "src C :results output :flags -std=c23 -Wall -Werror -Wextra -pedantic-errors"))
  (add-to-list 'org-structure-template-alist
               '("p" . "src python :results output")))



;; =======
;; SCRIPTS
;; =======

;; Code Runner (using compile mode)
(use-package compile
  :bind ("C-c r" . run-code)
  :custom
  (compilation-scroll-output t)
  :init
  (defun run-code ()
    "Run the current file interactively."
    (interactive)
    (unless buffer-file-name (user-error "No file to run"))
    (let* ((default-directory (file-name-directory buffer-file-name))
           (file (shell-quote-argument buffer-file-name))
           (exe (shell-quote-argument (file-name-sans-extension buffer-file-name)))
           (c-flags "-std=c23 -Wall -Werror -Wextra -pedantic-errors")
           (c++-flags "-std=c++23 -Wall -Werror -Wextra -pedantic-errors")
           (cmd (pcase major-mode
                  ((or 'c-mode 'c-ts-mode)
                   (format "clang %s %s -o %s && %s" c-flags file exe exe))
                  ((or 'c++-mode 'c++-ts-mode)
                   (format "clang++ %s %s -o %s && %s" c++-flags file exe exe))
                  ((or 'python-mode 'python-ts-mode)
                   (format "uv run %s" file))
                  (_ (user-error "Unsupported language")))))
      (pop-to-buffer (compile cmd t)))))
