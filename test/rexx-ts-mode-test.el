;;; rexx-ts-mode-test.el --- Tests for rexx-ts-mode -*- lexical-binding: t; -*-

;; SPDX-License-Identifier: GPL-3.0-or-later

(require 'ert)
(require 'cl-lib)

(ert-deftest rexx-ts-mode-registrations ()
  (skip-unless (require 'treesit nil t))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (should (cl-some
           (lambda (entry)
             (and (string= (car entry) "\\.rexx?\\'")
                  (eq (cdr entry) 'rexx-ts-mode)))
           auto-mode-alist))
  (should (cl-some
           (lambda (entry)
             (and (string= (car entry) "rexx\\|regina")
                  (eq (cdr entry) 'rexx-ts-mode)))
           interpreter-mode-alist)))

(ert-deftest rexx-ts-mode-builtins-regexp-matches-known-builtin ()
  (skip-unless (require 'treesit nil t))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (should (string-match-p rexx-ts-mode--builtins-regexp "ABS"))
  (should-not (string-match-p rexx-ts-mode--builtins-regexp "NOTAREXXBUILTIN")))

(ert-deftest rexx-ts-mode-fails-loudly-without-grammar ()
  (skip-unless (require 'treesit nil t))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (cl-letf (((symbol-function 'treesit-ready-p) (lambda (_lang) nil)))
    (with-temp-buffer
      (should-error (rexx-ts-mode) :type 'user-error))))

(ert-deftest rexx-ts-mode-initializes-buffer-locals-with-grammar ()
  (skip-unless (require 'treesit nil t))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (let ((setup-called nil))
    (cl-letf (((symbol-function 'treesit-ready-p) (lambda (_lang) t))
              ((symbol-function 'treesit-major-mode-setup)
               (lambda () (setq setup-called t)))
              ((symbol-function 'rexx-ts-mode--font-lock-settings)
               (lambda () :dummy-font-lock)))
      (with-temp-buffer
        (rexx-ts-mode)
        (should (eq major-mode 'rexx-ts-mode))
        (should (eq treesit-font-lock-settings :dummy-font-lock))
        (should (equal comment-start "/* "))
        (should (eq imenu-create-index-function #'rexx-ts-mode--imenu-index))
        (should setup-called)))))
