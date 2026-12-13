;;; my-editing.el --- Editing and Embark configuration -*- lexical-binding: t; -*-

;;; Editing

(use-package emacs)

(use-package subword
  :bind
  (:map my/editing-prefix-map
        ("f" . subword-forward)
        ("b" . subword-backward)))

(defun +match-pair ()
  "Jump to the matching delimiter or string boundary."
  (interactive)
  (let ((after (char-after))
        (before (char-before)))
    (cond
     ((and after (eq (char-syntax after) ?\())
      (goto-char (1- (scan-sexps (point) 1))))
     ((and after (eq (char-syntax after) ?\)))
      (goto-char (scan-sexps (1+ (point)) -1)))
     ((and before (eq (char-syntax before) ?\)))
      (goto-char (scan-sexps (point) -1)))
     ((nth 1 (syntax-ppss))
      (goto-char (nth 1 (syntax-ppss))))
     (t
      (user-error "No matching delimiter at point")))))

(use-package emacs
  :bind
  (:map goto-map
        ("%" . +match-pair))
  (:map mymacs-mode-map
        ("C-%" . +match-pair)
        ("C-M-^" . join-line)))

;;;; handling pairs (quotes, parens, etc.)
(use-package elec-pair
  :bind
  (:map mymacs-mode-map
        ("C-z" . delete-pair))
  :custom
  (delete-pair-blink-delay 0.0)
  (delete-pair-push-mark t)
  :init
  (electric-pair-mode))


(use-package embrace
  :ensure t
  :pin "melpa"
  :commands (embrace-add embrace-change embrace-delete embrace-commander)
  :bind
  (:map my/editing-prefix-map
        ("e" . embrace-commander)))

;;;; core editing / structural
;; Expreg expands regions; Easy-kill selects and kills things at point.
(use-package expreg
  :ensure t
  :bind
  (:map mymacs-mode-map
        ("C-=" . expreg-expand)
        ("C--" . expreg-contract)))

(use-package change-inner
  :ensure t
  :pin "melpa"
  :bind
  (:map my/leader-map
        ("C-i" . change-inner)
        ("C-o" . change-outer))
  (:map my/editing-prefix-map
        ("i" . change-inner)
        ("o" . change-outer)))

;; (use-package paredit
;;   :hook
;;   (emacs-lisp-mode . paredit-mode)
;;   (lisp-mode . paredit-mode)
;;   :bind

;;   (:map paredit-mode-map
;;         ("C-c f" . paredit-forward)
;;         ("C-c b" . paredit-backward)
;;         ("C-c d" . paredit-forward-down)
;;         ("C-c D" . paredit-backward-down)
;;         ("C-c (" . paredit-wrap-sexp)
;;         ("C-c C-)" . paredit-forward-slurp-sexp)
;;         ("C-c C-(" . paredit-backward-slurp-sexp)
;;         ("C-c C-l" . paredit-recenter-on-defun)
;;         ("C-j" . nil)
;;         ("M-s" . nil) ;; free the search map
;;         )
;;   (:repeat-map my/paredit-slurp-repeat-map
;;                ("C-)" . paredit-forward-slurp-sexp)
;;                ("C-(" . paredit-backward-slurp-sexp))
;;   :load-path "vendor")

(defvar-keymap my/mc-prefix-map :doc "Multiple-cursor (iedit) entry points.")
(keymap-set my/editing-prefix-map "m" my/mc-prefix-map)

(use-package iedit
  :ensure t
  :commands (iedit-mode iedit-mode-toggle-on-function)
  :pin "melpa"
  :bind
  (:map my/mc-prefix-map
        ("m" . iedit-mode)
        ("f" . iedit-mode-toggle-on-function)))

(use-package substitute
  :ensure t
  :bind
  (:map my/editing-prefix-map
        ("s" . substitute-target-in-defun)
        ("S" . substitute-target-in-buffer))
  :custom
  (substitute-fixed-letter-case t)
  :config
  (add-hook 'substitute-post-replace-functions #'substitute-report-operation))

;;;; embark
(use-package embark
  :ensure t
  :bind
  (:map mymacs-mode-map
        ("C-." . embark-act)
        ("C-," . embark-dwim)
        ("C-c ." . embark-act)
        ("C-c ," . embark-dwim))
  (:map minibuffer-mode-map
        ("C-c C-c" . embark-collect)
        ("C-c C-e" . embark-export)
        ("C-c C-m" . embark-select)
        ("C-c C-a" . embark-act-all))
  (:map minibuffer-local-map
        ("C-c C-c" . embark-collect)
        ("C-c C-e" . embark-export)
        ("C-c C-m" . embark-select)
        ("C-c C-a" . embark-act-all))
  :custom
  (embark-indicators '(embark-minimal-indicator
                       embark-highlight-indicator
                       embark-isearch-highlight-indicator))
  (prefix-help-command 'embark-prefix-help-command)
  :init
  (with-eval-after-load 'vertico
    (require 'vertico-multiform)
    (add-to-list 'vertico-multiform-categories '(embark-keybinding grid))
    (vertico-multiform-mode))
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameter (mode-line-format . none)))))

(use-package embark-consult
  :after consult
  :ensure t
  :hook (embark-collect-mode . consult-preview-at-point-mode))


(provide 'my-editing)
;;; my-editing.el ends here
