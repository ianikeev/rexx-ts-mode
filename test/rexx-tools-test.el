;;; rexx-tools-test.el --- Tests for rexx-tools -*- lexical-binding: t; -*-

;; SPDX-License-Identifier: GPL-3.0-or-later

(require 'ert)
(require 'flymake)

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
