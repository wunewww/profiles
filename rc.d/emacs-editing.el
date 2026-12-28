;; -*- lexical-binding: t; -*-

;; ===== Vertico =====
;; 新版补全插件依赖完整的 Compat 31（set-local、incf、decf 等）。
;; 如果此前在缺少 Compat 时编译过插件，安装 Compat 后还需重新编译，
;; 可加载同目录的 emacs-repair-completion.el，然后重启 Emacs。
(use-package compat
  :ensure t
  :demand t)

(use-package vertico
  :ensure t
  :custom
  ;; (vertico-scroll-margin 0) ;; Different scroll margin
  ;; (vertico-count 20) ;; Show more candidates
  (vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  ;; (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  :init
  (vertico-mode 1)
  :bind
  (:map vertico-map
        ("M-?" . minibuffer-completion-help)
        ("M-RET" . minibuffer-force-complete-and-exit)
        ("M-TAB" . minibuffer-complete)))

;; ===== save hist =====

(use-package savehist
  :init
  (savehist-mode 1))

;; ===== vterm =====

;; 在 use-package 外判断，原生 Windows 跳过安装和加载。
(when (and (not (memq system-type '(windows-nt ms-dos)))
           (fboundp 'module-load)
           (bound-and-true-p module-file-suffix))
  (use-package vterm
    :ensure t
    :commands (vterm vterm-other-window)))

;; ===== Eshell =====
;; 只调整历史记录，保留原生键位和提示符。
(setq eshell-history-size 10000
      eshell-hist-ignoredups t)

;; ===== emacs package =====
;; Emacs minibuffer configurations.
(use-package emacs
  :custom
  ;; Enable context menu. `vertico-multiform-mode' adds a menu in the minibuffer
  ;; to switch display modes.
  (context-menu-mode t)
  ;; Support opening new minibuffers from inside existing minibuffers.
  (enable-recursive-minibuffers t)
  ;; Hide commands in M-x which do not work in the current mode.  Vertico
  ;; commands are hidden in normal buffers. This setting is useful beyond
  ;; Vertico.
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; Do not allow the cursor in the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt)))

;; ===== orderless (use with Vertico) =====
;; Optionally use the `orderless' completion style.
(use-package orderless
  :ensure t
  :custom
  ;; Configure a custom style dispatcher (see the Consult wiki)
  ;; (orderless-style-dispatchers '(+orderless-consult-dispatch orderless-affix-dispatch))
  ;; (orderless-component-separator #'orderless-escapable-split-on-space)
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil)) ;; Disable defaults, use our settings

;; Emacs 31: partial-completion behaves like substring.
(when (boundp 'completion-pcm-leading-wildcard)
  (setq completion-pcm-leading-wildcard t))

;; ===== consult =====
;; search and navigate
(defun my-consult-ripgrep ()
  "Run Consult ripgrep when the external rg program is available."
  (interactive)
  (unless (executable-find "rg")
    (user-error "Ripgrep (rg) is not on PATH; install it and restart Emacs"))
  (call-interactively #'consult-ripgrep))

(use-package consult
  :ensure t
  :bind (("M-g l" . consult-line)          ;; 替代默认的 isearch，提供模糊预览
         ("M-g r" . my-consult-ripgrep))) ;; 调用时检查 rg，安装后即可使用

;; ===== M-w to yank =====

(defun my-kill-ring-save-line-or-region (beg end)
  "有选区时复制选中内容；无选区时复制当前整行。"
  (interactive
   (if (use-region-p)
       (list (region-beginning) (region-end))
     (list (line-beginning-position)
           (line-beginning-position 2))))

  (kill-ring-save beg end)

  (if (use-region-p)
      (message "Selected texts have been saved to killring.")
    (message "This line has been saved to killring.")))

(global-set-key (kbd "M-w") #'my-kill-ring-save-line-or-region)

;; ===== 共享界面设置 =====
(column-number-mode 1)
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
