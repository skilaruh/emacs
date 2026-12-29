;; -*- lexical-binding: t -*-

;; Increase to 100mb
(setq gc-cons-threshold 100000000)

(setq read-process-output-max (* 1024 1024)) ;; 1mb

(setenv "LSP_USE_PLISTS" "true") ;; for lsp-mode

(add-to-list 'initial-frame-alist '(visibility . nil))
(add-hook 'window-setup-hook #'make-frame-visible)

;; Frame appearance, applied before the first frame is drawn
(setq frame-inhibit-implied-resize t)

(add-to-list 'default-frame-alist '(font . "SauceCodePro Nerd Font 15"))
(add-to-list 'default-frame-alist '(menu-bar-lines . 0))
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))
(add-to-list 'default-frame-alist '(vertical-scroll-bars . nil))
(add-to-list 'default-frame-alist '(undecorated . t))
