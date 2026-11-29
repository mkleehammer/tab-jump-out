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
Shift or move off the home row. It’s a small change, but one that feels very natural once you try
it.

By default, `TAB` will jump over any of these characters:

    } ] ) > : ; ` ' "

This can be configured with the `tab-jump-out-delimiters` variable (also available through
`M-x customize-group RET tab-jump-out`).  The variable becomes
[buffer-local](https://www.gnu.org/software/emacs/manual/html_node/elisp/Buffer_002dLocal-Variables.html)
when set, so a mode hook can give it a different value for that mode.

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

## Installation

The package is available on [MELPA](https://melpa.org/), so you can install it with:

    M-x package-install [RET] tab-jump-out [RET]

If you are using `use-package`, you can use this to enable globally:

``` elisp
(use-package tab-jump-out
  :ensure t
  :config
  (tab-jump-out-global-mode 1))
```

If you only want it enabled in certain modes, don’t enable global mode.
Instead, add a hook to those modes:

``` elisp
(add-hook 'python-mode-hook #'tab-jump-out-mode)
```

You can also do this in use-package with the `:hook` keyword.

## License

tab-jump-out is distributed under the MIT License.
See the LICENSE file for details.
