;; -*- lexical-binding: t; -*-

;; ===== Eglot language servers =====

;; 打开项目文件后再检查服务器，让目录局部变量先生效。
(defun my-eglot-ensure-in-project ()
  "Start Eglot for project files with a configured language server."
  (when (and buffer-file-name
             (project-current nil)
             (require 'eglot)
             (not (eglot-managed-p))
             ;; Emacs 30 内部接口。非交互探测失败时跳过，保留手动启动。
             (or (not (fboundp 'eglot--guess-contact))
                 (ignore-errors (eglot--guess-contact))))
    (eglot-ensure)))

(add-hook 'find-file-hook #'my-eglot-ensure-in-project)

(use-package eglot
  :ensure nil
  :bind
  (:map eglot-mode-map
        ("C-c r" . eglot-rename)
        ("C-c o" . eglot-code-action-organize-imports)
        ("C-c h" . eldoc)
        ("C-c t" . eglot-format)
        ("C-c T" . eglot-format-buffer)
        ("C-c d" . xref-find-definitions)))

;; ===== Package management =====

(require 'package)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(load custom-file 'noerror 'nomessage)

;; 让 Eglot 按需调用 gfm-view-mode 渲染 Markdown 文档。
(use-package markdown-mode
  :ensure t
  :commands gfm-view-mode)

;; 新开 ElDoc 窗口时放在底部，约占窗口高度的三成。
(add-to-list 'display-buffer-alist
             '("\\`\\*eldoc\\*\\'"
               (display-buffer-reuse-window display-buffer-at-bottom)
               (window-height . 0.3)))

;; ===== 备份与临时文件 =====
;; 常规备份 file~ 留在原文件旁，自动保存和锁文件按完整路径区分。
(setq make-backup-files t
      backup-directory-alist nil)
(let ((autos (expand-file-name "auto-save/" user-emacs-directory))
      (locks (expand-file-name "locks/" user-emacs-directory)))
  (make-directory autos t)
  (make-directory locks t)
  (setq auto-save-file-name-transforms `((".*" ,autos sha256))
        lock-file-name-transforms `((".*" ,locks sha256))))

;; ===== Dark, muted theme =====
(use-package catppuccin-theme
  :ensure t
  :defer t)  ;; 只负责安装，下面统一用 load-theme 加载。

;; Frappé 比 Mocha 背景略亮，保留柔和的文字和语法颜色。
(setq catppuccin-flavor 'frappe
      catppuccin-italic-comments nil
      catppuccin-italic-variables nil
      catppuccin-italic-blockquotes nil)

(let ((gc-cons-threshold (max gc-cons-threshold (* 64 1024 1024)))
      (gc-cons-percentage (max gc-cons-percentage 0.6)))
  (if (memq 'catppuccin (custom-available-themes))
      (progn
        (load-theme 'catppuccin t)
        ;; 提高注释的辨认度；覆盖属于主题，关闭主题后也会随之撤销。
        (custom-theme-set-faces
         'catppuccin
         '(font-lock-comment-face ((t (:foreground "#a5adce" :slant normal))))
         '(font-lock-comment-delimiter-face
           ((t (:inherit font-lock-comment-face :foreground "#a5adce" :slant normal))))))
    (load-theme 'modus-vivendi t)
    (message "Catppuccin is not installed; using built-in modus-vivendi")))

;; ===== Custom Keybindings =====

;; GUI 中使用 C-; 注释或取消注释，保留 Emacs 默认绑定。
;; (global-unset-key (kbd "C-x C-;"))
;; (global-set-key (kbd "C-x M-;") #'comment-line) ;; 把 comment-line 绑定到 C-x M-;
(global-set-key (kbd "C-;") #'comment-line)

;; 给输入法留出 C-SPC。C-u C-, 使用 Emacs 原生的标记回跳。
;; 用 C-u C-, 向前跳转，C-u C-. 向后跳转
(global-unset-key (kbd "C-SPC"))
(keymap-global-set "C-," #'set-mark-command)

(defun my-next-mark (arg)
  "With a prefix argument, move forward in the local mark ring."
  (interactive "P")
  (unless arg
    (user-error "Use C-u C-. to jump to the next mark"))
  (unless (and (mark t) mark-ring)
    (user-error "No other mark in this buffer"))
  ;; 回跳后，刚访问的标记在环尾。反向旋转一步，让下一次回跳能原路返回。
  (when (= (point) (car (last mark-ring)))
    (setq mark-ring (nreverse mark-ring))
    (pop-mark)
    (setq mark-ring (nreverse mark-ring)))
  (goto-char (car (last mark-ring)))
  (deactivate-mark))

(keymap-global-set "C-." #'my-next-mark)

;; ===== JSON / TOML / YAML =====
(use-package json-mode
  :ensure t
  :mode "\\.json\\'")

(use-package toml-mode
  :ensure t
  :mode "\\.toml\\'")

(use-package yaml-mode
  :ensure t
  :mode "\\.ya?ml\\'")
