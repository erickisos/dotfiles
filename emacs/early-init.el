;;; early-init.el --- Description -*- lexical-binding: t; -*-
;;
;; Copyright (C) 2026 Erick G. Islas Osuna
;;
;; Author: Erick G. Islas Osuna <erick@tliwaka.com.mx>
;; Maintainer: Erick G. Islas Osuna <erick@tliwaka.com.mx>
;; Created: December 01, 2026
;; Modified: December 01, 2026
;; Version: 0.0.1
;; Keywords: abbrev bib c calendar comm convenience data docs emulations extensions faces files frames games hardware help hypermedia i18n internal languages lisp local maint mail matching mouse multimedia news outlines processes terminals tex text tools unix vc
;; Homepage: https://github.com/erickisos/early-init
;; Package-Requires: ((emacs "24.3"))
;;
;; This file is not part of GNU Emacs.
;;
;;; Commentary:
;;
;;  Description
;;
;;; Code:

(setq package-quickstart t)
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

;; No toolbar (the big icon row under the titlebar); set here to avoid a flash.
(push '(tool-bar-lines . 0) default-frame-alist)
(setq tool-bar-mode nil)

;; macOS: titlebar blends with the theme; no title text or proxy icon.
(when (eq system-type 'darwin)
  (add-to-list 'default-frame-alist '(ns-transparent-titlebar . t))
  (add-to-list 'default-frame-alist '(ns-appearance . dark))
  (add-to-list 'default-frame-alist '(fullscreen . maximized))
  (setq ns-use-proxy-icon nil
        frame-title-format nil))

(provide 'early-init)
;;; early-init.el ends here
