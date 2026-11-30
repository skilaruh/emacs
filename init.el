;; -*- lexical-binding: t -*-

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
  (doom-themes-enabled-italic t) ; if nil, italics is universally disabled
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


;; General Settings
(fido-vertical-mode)
(electric-pair-mode 1)
(setq auto-save-default nil)
(setq backup-directory-alist '(("." . "~/.emacs.d/backups")))
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(setq-default tab-always-indent nil)
(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)
