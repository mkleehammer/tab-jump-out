;;; tab-jump-out.el --- Use tab to jump out of delimiter pairs  -*- lexical-binding: t -*-
;;
;; Copyright (C) 2015 Zhang Kai Yu
;; Copyright (C) 2023, 2026 Michael Kleehammer
;;
;; Version: 2.2.0
;; Author: Zhang Kai Yu <yeannylam@gmail.com>
;; Maintainer: Michael Kleehammer <michael@kleehammer.com>
;; URL: https://github.com/mkleehammer/tab-jump-out
;; Keywords: convenience
;; Package-Requires: ((emacs "24.4"))
;;
;; This file is NOT part of GNU Emacs.
;;
;; Permission is hereby granted, free of charge, to any person obtaining a copy
;; of this software and associated documentation files (the "Software"), to deal
;; in the Software without restriction, including without limitation the rights
;; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;; copies of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:
;;
;; The above copyright notice and this permission notice shall be included in all
;; copies or substantial portions of the Software.
;;
;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
;; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;; SOFTWARE.

;;; Commentary:
;;
;; This package provides an Emacs minor mode that makes TAB "jump out" of
;; closing parentheses, quotes, and similar characters.  When point is on one
;; of these characters, pressing TAB moves point forward past it.
;;
;; I use Emacs' `electric-pair-mode', which means entering an open parenthesis
;; causes the closing one to be entered also, with the cursor in between.  When
;; I finish typing the contents, the cursor is on the closing parenthesis and I
;; want to move out.  `electric-pair-mode' allows you to type the closing
;; character and it will step over it instead of inserting another.
;;
;; This mode simplifies that step by using the same key, TAB, to step out
;; regardless of the closing character the cursor is on.  It is a small
;; convenience, but I find it very handy.
;;
;; The characters it will jump over are in `tab-jump-out-delimiters' and
;; default to:
;;
;;     } ] ) > : ; ` ' "
;;
;; TAB keeps its normal meaning in a few places so that it can still indent and
;; navigate:
;;
;; - When only whitespace precedes point on the line, TAB indents as usual.
;;   Set `tab-jump-out-in-indentation' to jump there too.
;; - In read-only buffers, such as help and Info buffers, TAB is left alone.
;; - Other TAB bindings that take precedence over minor modes, such as the
;;   yasnippet field keymap and `completion-preview-mode', still win.
;;
;; If TAB jumps over a character when you wanted to indent, press TAB again:
;; most programming modes indent the whole line when TAB is pressed anywhere
;; on it.
;;
;; Installation
;;
;; The tab-jump-out package is available on MELPA, so you can install it with:
;;
;;     M-x package-install [RET] tab-jump-out [RET]
;;
;; If you are using use-package, you can use this to enable it globally:
;;
;;     (use-package tab-jump-out
;;       :ensure t
;;       :config (tab-jump-out-global-mode 1))
;;
;; To use it only in some modes, don't enable the global mode.  Instead, add
;; `tab-jump-out-mode' to the hooks of the modes you want it in:
;;
;;     (add-hook 'python-mode-hook #'tab-jump-out-mode)

;;; Code:

(defgroup tab-jump-out nil
  "Use TAB to jump out of delimiter pairs."
  :group 'editing
  :prefix "tab-jump-out-")

(defcustom tab-jump-out-delimiters '("}" "]" ")" ">" ":" ";" "`" "'" "\"")
  ;; I'm not crazy about this description, but I want "jump" and "out" in it.
  ;; Normally I'd call the action "jumping over", but I've called it "move past"
  ;; so we don't have the word "jump" in there twice which sounds too busy.
  "The characters that tab will move past to jump out.
Each element is a string of one character.  This variable is
buffer-local when set, so a mode hook can give it a different
value for that mode."
  :type '(repeat (string :tag "Character"))
  :group 'tab-jump-out)
(make-variable-buffer-local 'tab-jump-out-delimiters)

(defcustom tab-jump-out-in-indentation nil
  "Non-nil means TAB jumps out even when point is in a line's indentation.
When nil, TAB on a delimiter that only whitespace precedes on its
line keeps its normal binding, which usually indents the line."
  :type 'boolean
  :group 'tab-jump-out)

;;;###autoload
(defun tab-jump-out ()
  "Jump over the delimiter at point."
  (interactive)
  (forward-char 1))

(defun tab-jump-out--on-delimiter-p ()
  "Return non-nil if point is on a delimiter character."
  (and (char-after)
       (member (char-to-string (char-after)) tab-jump-out-delimiters)))

(defun tab-jump-out--in-indentation-p ()
  "Return non-nil if only whitespace precedes point on its line."
  (save-excursion
    (skip-chars-backward " \t")
    (bolp)))

(defun tab-jump-out--enabled-p ()
  "Return non-nil if TAB should jump out at point."
  (and (not buffer-read-only)
       (tab-jump-out--on-delimiter-p)
       (or tab-jump-out-in-indentation
           (not (tab-jump-out--in-indentation-p)))))

(defvar tab-jump-out-mode-map
  (let ((map (make-sparse-keymap)))
    ;; The filter ensures the key binding is only enabled when TAB should jump
    ;; out at point.  If you bind this to a different key, be sure to copy the
    ;; filter.
    ;;
    ;; The binding must be TAB and not [tab].  A [tab] binding stops Emacs from
    ;; translating the <tab> function key to TAB, so it would never run in a
    ;; terminal and would pre-empt TAB bindings that should take precedence.
    (define-key map (kbd "TAB")
      `(menu-item "" tab-jump-out
                  :filter ,(lambda (cmd)
                             (when (tab-jump-out--enabled-p)
                               cmd))))
    map)
  "Keymap for `tab-jump-out-mode'.")

;;;###autoload
(define-minor-mode tab-jump-out-mode
  "A minor mode that allows you to jump out with tab."
  :group 'tab-jump-out
  :keymap tab-jump-out-mode-map)

;;;###autoload
(define-globalized-minor-mode tab-jump-out-global-mode tab-jump-out-mode
  (lambda () (tab-jump-out-mode 1))
  :group 'tab-jump-out)


(provide 'tab-jump-out)
;;; tab-jump-out.el ends here
