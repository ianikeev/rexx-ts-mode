;;; rexx-tools-test.el --- Tests for rexx-tools -*- lexical-binding: t; -*-

;; SPDX-License-Identifier: GPL-3.0-or-later

(require 'ert)
(require 'flymake)
(require 'cl-lib)

(add-to-list 'load-path default-directory)
(require 'rexx-tools)

(ert-deftest rexx-check-command-for-regina ()
  (let ((rexx-checker 'regina))
    (should (equal (rexx-check-command "/tmp/sample.rex")
                   '("regina" "-c" "/tmp/sample.rex" "/dev/null")))))

(ert-deftest rexx-check-command-for-rexxc ()
  (let ((rexx-checker 'rexxc))
    (should (equal (rexx-check-command "/tmp/sample.rex")
                   '("rexxc" "/tmp/sample.rex")))))

(ert-deftest rexx-checker-default-is-oorexx ()
  (should (eq rexx-checker 'rexxc)))

(ert-deftest rexx-parse-diagnostics-finds-error-lines ()
  (with-temp-buffer
    (insert "say 1\nif then\nsay 3\n")
    (let ((diags (rexx-parse-diagnostics
                  "Error 64.1: Syntax error at line 2 in file /tmp/x.rex"
                  (current-buffer))))
      (should (= (length diags) 1))
      (should (= (line-number-at-pos
                  (flymake-diagnostic-beg (car diags)))
                 2)))))

(ert-deftest rexx-format-buffer-prefers-eglot-when-managed ()
  (let ((called nil)
        (rexx-format-style 'auto))
    (cl-letf (((symbol-function 'eglot-format-buffer)
               (lambda () (setq called 'eglot))))
      (with-temp-buffer
        (setq-local eglot-managed-mode t)
        (rexx-format-buffer))
      (should (eq called 'eglot)))))

(ert-deftest rexx-format-buffer-falls-back-to-indent-region ()
  (let ((called nil)
        (eglot-managed-mode nil)
        (rexx-format-style 'auto))
    (cl-letf (((symbol-function 'indent-region)
               (lambda (_beg _end &optional _column)
                 (setq called 'indent))))
      (with-temp-buffer
        (insert "say 'x'\n")
        (rexx-format-buffer))
      (should (eq called 'indent)))))

(ert-deftest rexx-format-buffer-lsp-only-errors-without-eglot ()
  (let ((rexx-format-style 'lsp-only)
        (eglot-managed-mode nil))
    (with-temp-buffer
      (should-error (rexx-format-buffer) :type 'user-error))))

(ert-deftest rexx-format-use-lsp-only-command ()
  (let ((rexx-format-style 'auto))
    (rexx-format-use-lsp-only)
    (should (eq rexx-format-style 'lsp-only))))

(ert-deftest rexx-format-on-save-mode-manages-hook ()
  (with-temp-buffer
    (rexx-format-on-save-mode 1)
    (should (memq #'rexx--format-before-save before-save-hook))
    (rexx-format-on-save-mode 0)
    (should-not (memq #'rexx--format-before-save before-save-hook))))

(ert-deftest rexx-enable-lsp-format-on-save-command ()
  (let ((rexx-format-style 'auto))
    (with-temp-buffer
      (rexx-enable-lsp-format-on-save)
      (should (eq rexx-format-style 'lsp-only))
      (should rexx-format-on-save-mode)
      (should (memq #'rexx--format-before-save before-save-hook)))))

(ert-deftest rexx-tools-setup-binds-keys-and-flymake-backend ()
  (with-temp-buffer
    (let ((rexx-enable-format-on-save nil))
      (setq-local flymake-diagnostic-functions nil)
      (rexx-tools-setup)
      (should (eq (key-binding (kbd "C-c C-r")) #'rexx-run))
      (should (eq (key-binding (kbd "C-c C-k")) #'rexx-check))
      (should (eq (key-binding (kbd "C-c C-f")) #'rexx-format-buffer))
      (should (memq #'rexx-flymake-backend flymake-diagnostic-functions))
      (should-not rexx-format-on-save-mode))))

(ert-deftest rexx-tools-setup-can-enable-format-on-save ()
  (with-temp-buffer
    (let ((rexx-enable-format-on-save t))
      (rexx-tools-setup)
      (should rexx-format-on-save-mode)
      (should (memq #'rexx--format-before-save before-save-hook)))))
