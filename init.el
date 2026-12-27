;; -*- lexical-binding: t -*-

;;==========
;; INIT/MISC
;;==========

;; Set Custom's autogen settings to different location
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror)

;; Packages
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
  ;; Readable selected candidate in fido/icomplete mode
  (with-eval-after-load 'icomplete
    (set-face-attribute 'icomplete-selected-match nil
                        :inherit 'region
                        :background 'unspecified
                        :foreground 'unspecified))
  (set-face-background 'cursor "#F7CD7A"))

;; Modeline Setup
(use-package nerd-icons
  :ensure t
  :custom
  (nerd-icons-font-family "SauceCodePro Nerd Font"))

(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1)
  :config
  (setq doom-modeline-env-python-command (lambda () '("uv" "run" "python" "--version"))))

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
  :init
  (setq-default tab-always-indent nil
                indent-tabs-mode nil
                c-basic-offset 4)
  :config
  (fido-vertical-mode 1)
  (electric-pair-mode 1)
  (global-display-line-numbers-mode 1)
  (global-tab-line-mode t)
  (which-key-mode 1))

;; Treesitter
(use-package treesit
  :config
  (setopt treesit-enabled-modes t
          treesit-auto-install-grammar 'ask)
  (setq treesit-font-lock-level 4))

;; LSP Configuration
(use-package eglot
  :hook
  ((c-mode c-ts-mode c++-mode c++-ts-mode python-base-mode) . eglot-ensure)
  :bind (:map eglot-mode-map
              ("C-c d" . eldoc)
              ("C-c a" . eglot-code-actions))
  :custom
  (eglot-sync-connect nil)
  (eglot-ignored-server-capabilities '(:documentOnTypeFormattingProvider))
  :config
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("uv" "run" "rass" "python"))))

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

;; Code Completion
(use-package corfu
  :ensure t
  :hook
  (prog-mode . corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-trigger ".")
  (corfu-quit-no-match 'separator)
  :config
  (keymap-unset corfu-map "RET"))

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
      (pop-to-buffer (compilation-start cmd t)))))
