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
  (let ((setup-called nil)
        (rexx-ts-comment-style 'block))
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

(ert-deftest rexx-ts-mode-line-comment-style ()
  (skip-unless (require 'treesit nil t))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (let ((rexx-ts-comment-style 'line))
    (cl-letf (((symbol-function 'treesit-ready-p) (lambda (_lang) t))
              ((symbol-function 'treesit-major-mode-setup) (lambda ())))
      (with-temp-buffer
        (rexx-ts-mode)
        (should (equal comment-start "-- "))
        (should (equal comment-end ""))
        (should (equal comment-start-skip "--+ *"))))))

(ert-deftest rexx-ts-mode-indent-simple-do-end ()
  (skip-unless (and (require 'treesit nil t) (treesit-ready-p 'rexx)))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (with-temp-buffer
    (insert "do i = 1 to 2\nsay i\nend\n")
    (rexx-ts-mode)
    (indent-region (point-min) (point-max))
    (should (equal (buffer-string)
                   "do i = 1 to 2\n   say i\nend\n"))))

(ert-deftest rexx-ts-mode-imenu-groups-core-directives ()
  (skip-unless (and (require 'treesit nil t) (treesit-ready-p 'rexx)))
  (add-to-list 'load-path default-directory)
  (require 'rexx-ts-mode)
  (with-temp-buffer
    (insert "::class \"Account\"\n::method init\n::routine helper\n")
    (rexx-ts-mode)
    (let ((idx (rexx-ts-mode--imenu-index)))
      (should (assoc "Classes" idx))
      (should (assoc "Methods" idx))
      (should (assoc "Routines" idx)))))
