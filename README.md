# rexx-ts-mode

Tree-sitter major mode for **Rexx** and **ooRexx** for Emacs.

## Prerequisites

You need the Rexx tree-sitter grammar (`rexx.so`).

Install via Emacs:

```emacs-lisp
(add-to-list
 'treesit-language-source-alist
 '(rexx "https://github.com/ianikeev/tree-sitter-rexx" nil nil "src"))
;; Then run:
;; M-x treesit-install-language-grammar RET rexx RET
```

Or build/install manually from `tree-sitter-rexx`:

```sh
make build
make install-emacs
```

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

;; Optional: OO-first helper keys + Flymake backend
(add-hook 'rexx-ts-mode-hook #'rexx-tools-setup)

;; Optional: Eglot wiring for rexx-lsp
(setq rexx-lsp-program '("rexx-lsp"))
;; (setq rexx-lsp-program '("rexx-lsp" "--regina-check"))
(rexx-eglot-setup)
(add-hook 'rexx-ts-mode-hook #'eglot-ensure)
```

`rexx-ts-mode` expects the Rexx tree-sitter grammar (`rexx.so`) to be available in your `treesit-extra-load-path` (or installed under standard tree-sitter directories).

## OO-first defaults and helpers

When `rexx-tools` is enabled (`M-x rexx-tools-setup`), keys are:

- `C-c C-r` run script (defaults to ooRexx `rexx` when no shebang)
- `C-c C-k` syntax check (`rexxc` by default, ooRexx-first)
- `C-c C-f` format buffer (Eglot formatter when available, otherwise indent-region)

Set `rexx-checker` to `regina` if you need classic-Rexx checker behavior.

If grammar is missing, `rexx-ts-mode` now fails with explicit install instructions.

## Comment style

`rexx-ts-mode` defaults editor comment commands to ooRexx line comments (`--`).
Set `rexx-ts-comment-style` to `block` if you prefer classic `/* ... */`.

## Formatting policy alignment

Use `rexx-format-style` to control formatter behavior:

- `auto` (default): Eglot when available, else local indentation
- `lsp-only`: strict LSP formatting only (errors if Eglot is not active)
- `local-indent`: always local indentation

For strict single-style workflows, run:

```emacs-lisp
(rexx-format-use-lsp-only)
```

### LSP-only autoformat on save (recommended for one-style workflow)

```emacs-lisp
(setq rexx-format-style 'lsp-only)
(add-hook 'rexx-ts-mode-hook #'rexx-format-on-save-mode)
```

Or enable it via tools setup:

```emacs-lisp
(setq rexx-enable-format-on-save t
      rexx-format-style 'lsp-only)
```

## License

GPL-3.0-or-later — see [LICENSE](LICENSE).

## Test

```sh
make test
```
