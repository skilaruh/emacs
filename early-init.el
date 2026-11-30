;; -*- lexical-binding: t -*-

;; Minimize garbage collection during startup (covers package loading too)
(setq gc-cons-threshold most-positive-fixnum)

;; Lower threshold back to 8 MiB (default is 800kB)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (expt 2 23))))

;; Frame appearance, applied before the first frame is drawn
(add-to-list 'default-frame-alist '(font . "SauceCodePro Nerd Font 15"))
(add-to-list 'default-frame-alist '(menu-bar-lines . 0))
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))
(add-to-list 'default-frame-alist '(vertical-scroll-bars . nil))
