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

## OO-first defaults and helpers

When `rexx-tools` is enabled (`M-x rexx-tools-setup`), keys are:

- `C-c C-r` run script (defaults to ooRexx `rexx` when no shebang)
- `C-c C-k` syntax check (`rexxc` by default, ooRexx-first)
- `C-c C-f` format buffer (Eglot formatter when available, otherwise indent-region)

Set `rexx-checker` to `regina` if you need classic-Rexx checker behavior.

## License

GPL-3.0-or-later — see [LICENSE](LICENSE).

## Test

```sh
make test
```
