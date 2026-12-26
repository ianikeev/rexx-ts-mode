EMACS ?= emacs

.PHONY: test

test:
	$(EMACS) -Q --batch -L . -L test \
	  -l test/rexx-tools-test.el \
	  -l test/rexx-ts-mode-test.el \
	  -f ert-run-tests-batch-and-exit
