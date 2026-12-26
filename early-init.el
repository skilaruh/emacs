;; -*- lexical-binding: t -*-

;; Minimize garbage collection during startup (covers package loading too)
(setq gc-cons-threshold most-positive-fixnum)

;; Lower threshold back to 8 MiB (default is 800kB)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 8 1024 1024))))

(add-to-list 'initial-frame-alist '(visibility . nil))
(add-hook 'window-setup-hook #'make-frame-visible)

;; Frame appearance, applied before the first frame is drawn
(setq frame-inhibit-implied-resize t)

(add-to-list 'default-frame-alist '(font . "SauceCodePro Nerd Font 15"))
(add-to-list 'default-frame-alist '(menu-bar-lines . 0))
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))
(add-to-list 'default-frame-alist '(vertical-scroll-bars . nil))
(add-to-list 'default-frame-alist '(undecorated . t))
