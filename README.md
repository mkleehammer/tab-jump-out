# tab-jump-out

[![MELPA](https://melpa.org/packages/tab-jump-out-badge.svg)](https://melpa.org/#/tab-jump-out)

**tab-jump-out** is a small Emacs minor mode that makes the `TAB` key “jump out” of closing
parentheses, braces, quotes, and similar punctuation.

`tab-jump-out` is simple but satisfying — once you start using it, `TAB` will feel like the
natural way to step out of parentheses and quotes.

## Overview

When using Emacs’ built-in `electric-pair-mode`, typing an opening parenthesis automatically inserts
the matching closing one, leaving the cursor inside the pair. Normally, you would type the closing
character again to move past it:

    (|) → ()|

With **tab-jump-out** enabled, pressing `TAB` performs that jump for you — no need to reach for
Shift or move off the home row.

By default, `TAB` will jump over any of these characters:

    } ] ) > : ; ` ' "

This can be configured with the `tab-jump-out-delimiters` variable (also available through
`M-x customize-group RET tab-jump-out`).  The variable becomes
[buffer-local](https://www.gnu.org/software/emacs/manual/html_node/elisp/Buffer_002dLocal-Variables.html)
when set, so a mode hook can give it a different value for that mode.

To change the delimiters everywhere, set the default value with `setopt`, `setq-default` or
Customize.  A plain `setq` in your init file changes only the current buffer.  To change them
for one mode, use `setq` in that mode's hook:

``` elisp
;; Everywhere: don't jump over colons.
(setopt tab-jump-out-delimiters '("}" "]" ")" ">" ";" "`" "'" "\""))

;; Only in Emacs Lisp buffers: don't jump over semicolons.
(add-hook 'emacs-lisp-mode-hook
          (lambda ()
            (setq tab-jump-out-delimiters '("}" "]" ")" ">" ":" "`" "'" "\""))))
```

### Where TAB keeps its normal meaning

`TAB` still indents and navigates in a few places:

- **Indentation.** When only whitespace precedes point on the line, `TAB` indents as usual, so
  `TAB` on a badly indented `}` fixes the indentation instead of jumping.  Set
  `tab-jump-out-in-indentation` to `t` to jump there too.
- **Read-only buffers.** In help, Info and other read-only buffers, `TAB` keeps its own binding.
- **Other TAB bindings with higher precedence.** Keymaps that override minor modes, such as
  yasnippet's field keymap and `completion-preview-mode`, still get `TAB`, so you can move
  between snippet fields and accept completion previews next to a closing delimiter.

Elsewhere, if `TAB` jumps over a character when you wanted to indent, press `TAB` again: most
programming modes indent the whole line when `TAB` is pressed anywhere on it.

`tab-jump-out` works in both graphical frames and terminals.

### `TAB` vs `<tab>`

Emacs has two different events for the Tab key, and which one a keymap binds decides whether
the binding works everywhere and which binding wins:

- **`TAB`** is the ASCII tab character, code 9.  It is the same event as **`C-i`**, so
  `(kbd "TAB")`, `(kbd "C-i")`, `"\t"`, `[?\t]` and `[9]` all name it.  A terminal can only send
  this one.
- **`<tab>`** is a function key that graphical frames send for the Tab key.  It is written
  `(kbd "<tab>")` or `[tab]`.

In a graphical frame, Emacs first looks for a binding of `<tab>`.  Only if no active keymap binds
`<tab>` does it translate the event to `TAB` (through `local-function-key-map`) and look that up.
So a `<tab>` binding works only in graphical frames, and it beats every `TAB` binding,
whatever their precedence: a minor mode that binds `<tab>` takes the key from yasnippet fields
and from `completion-preview-mode`, even though they deliberately override minor modes.

`tab-jump-out` binds `TAB`, so it works in terminals and leaves higher-precedence `TAB` bindings
in charge.  If you bind your own Tab commands, `TAB` is usually the right choice too.  To see
which form is in effect, press `C-h k` then the Tab key: the help buffer says `<tab> runs ...`
when a `<tab>` binding was found, and `TAB (translated from <tab>) runs ...` when Emacs fell
back to `TAB`.

`S-TAB` is different again.  In graphical frames it arrives as `<S-tab>` and is translated to
`<backtab>`, so bind `<backtab>` for it.

## Installation

The package is available on [MELPA](https://melpa.org/), so you can install it with:

    M-x package-install [RET] tab-jump-out [RET]

If you are using `use-package`, you can use this to enable it globally:

``` elisp
(use-package tab-jump-out
  :ensure t
  :config
  (tab-jump-out-global-mode 1))
```

If you only want it enabled in certain modes, don’t enable the global mode.
Instead, add a hook to those modes:

``` elisp
(add-hook 'python-mode-hook #'tab-jump-out-mode)
```

or with use-package's `:hook` keyword:

``` elisp
(use-package tab-jump-out
  :ensure t
  :hook (python-mode . tab-jump-out-mode))
```

## License

tab-jump-out is distributed under the MIT License.
See the LICENSE file for details.
