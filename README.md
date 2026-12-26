# rexx-ts-mode

Tree-sitter major mode for **Rexx** and **ooRexx** for Emacs.

## Install with Quelpa

```emacs-lisp
(quelpa
 '(rexx-ts-mode
   :fetcher github
   :repo "ianikeev/rexx-ts-mode"))
```

## Basic setup

```emacs-lisp
(require 'rexx-ts-mode)
(require 'rexx-tools) ; optional: run/check helpers + eglot wiring
```

`rexx-ts-mode` expects the Rexx tree-sitter grammar (`rexx.so`) to be available in your `treesit-extra-load-path` (or installed under standard tree-sitter directories).

## Test

```sh
make test
```
