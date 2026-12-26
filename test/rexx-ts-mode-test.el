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
