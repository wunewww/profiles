;; -*- lexical-binding: t; -*-

;; ===== Emacs Configuration =====

;; 本配置使用内置 use-package 和 Eglot。
(when (version< emacs-version "30.1")
  (error "This configuration requires Emacs 30.1 or newer"))

(setq inhibit-splash-screen t)
(setq inhibit-startup-message t)
(setq initial-scratch-message "")

;; ===== Emacs server 与配置重载 =====

;; daemon 自行启动服务，普通会话只在没有同名服务时启动。
(unless (or noninteractive (daemonp))
  (require 'server)
  (unless (server-running-p)
    (server-start)))

;; 记录本文件路径，也支持由 init.el 加载的独立配置文件。
(defvar my-config-file (or load-file-name buffer-file-name user-init-file))

(defun my-reload-config ()
  "Reload the configuration in the current Emacs session."
  (interactive)
  (unless (and my-config-file (file-readable-p my-config-file))
    (user-error "Cannot read configuration: %s" my-config-file))
  (when-let* ((buf (find-buffer-visiting my-config-file)))
    (with-current-buffer buf
      (when (buffer-modified-p)
        (unless (y-or-n-p "Save configuration and reload? ")
          (user-error "Reload cancelled"))
        (save-buffer))))
  (load-file my-config-file)
  (message "Reloaded %s" my-config-file))

(defun my-restart-emacs ()
  "Restart Emacs after confirmation, disconnecting all clients."
  (interactive)
  (unless (commandp 'restart-emacs)
    (user-error "Restart unavailable in this Emacs build"))
  (when (yes-or-no-p "Restart Emacs and disconnect all clients? ")
    (let ((current-prefix-arg nil))
      (call-interactively #'restart-emacs))))

;; 保留 Emacs 默认行为，缓冲区有修改时先确认。
(global-set-key (kbd "C-x x g") #'revert-buffer-quick)

;; ===== Focus the graphical window after startup =====
;; 从终端直接启动 Emacs.app 内的程序时，窗口可能出现在终端后面。
;; 等窗口初始化完成再请求置前和键盘焦点；只在启动时执行一次，
;; 不持续抢焦点，也不影响 emacs -nw。最终是否允许聚焦由系统决定。
(defun my-focus-startup-frame ()
  "Raise and focus the initial graphical frame after startup."
  (when (display-graphic-p)
    (select-frame-set-input-focus (selected-frame))))

(add-hook 'window-setup-hook #'my-focus-startup-frame)

;; 新文件默认 UTF-8 / LF，读取已有文件时自动识别换行符。
(prefer-coding-system 'utf-8)
(setq-default buffer-file-coding-system 'utf-8-unix)

;; 机器专属的 Customize 设置留在本机。
(setq custom-file (expand-file-name "custom-local.el" user-emacs-directory))

;; 保留已有 PATH 的优先级，同时让 Emacs 和子进程找到常用工具。
(let ((dirs (pcase system-type
              ('darwin '("/opt/homebrew/bin" "/usr/local/bin" "~/.local/bin"))
              ('windows-nt
               (when-let* ((appdata (getenv "APPDATA")))
                 (list (expand-file-name "npm" appdata)))))))
  (dolist (dir dirs)
    (let ((path (directory-file-name (expand-file-name dir))))
      (when (file-directory-p path)
        (add-to-list 'exec-path path t)
        (unless (member path (split-string (or (getenv "PATH") "") path-separator t))
          (setenv "PATH" (if (getenv "PATH")
                             (concat (getenv "PATH") path-separator path)
                           path)))))))

;; 图形界面优先 Ubuntu Mono，中文及缺字优先回退到霞鹜文楷等宽。
(defun my-setup-frame-font (frame)
  (when (display-graphic-p frame)
    (let* ((families (font-family-list frame))
           (wenkai (seq-find
                    (lambda (name) (member name families))
                    '("LXGW WenKai Mono Medium" "霞鹜文楷等宽 Medium"
                      "LXGW WenKai Mono" "霞鹜文楷等宽"
                      "LXGW WenKai Medium" "霞鹜文楷 Medium"
                      "LXGW WenKai" "霞鹜文楷")))
           (primary (if (member "Ubuntu Mono" families) "Ubuntu Mono" wenkai)))
      (when primary
        (set-face-attribute 'default frame :family primary
                            :weight 'medium :height 98))
      (when wenkai
        (let ((font (font-spec :family wenkai :weight 'medium)))
          (dolist (target '(han (#x3000 . #x303f) (#xff01 . #xff60) nil))
            (set-fontset-font nil target font frame 'prepend)))))))

(my-setup-frame-font (selected-frame))
(add-hook 'after-make-frame-functions #'my-setup-frame-font)

;; ===== Mouse Support =====

(require 'mouse)

(defun my-setup-terminal (&optional frame)
  "Enable xterm features only for a compatible text FRAME."
  (with-selected-frame (or frame (selected-frame))
    ;; 原生 Windows 使用自己的鼠标和剪贴板接口；WSL 的 system-type
    ;; 是 gnu/linux，仍可使用下面的终端设置。也兼容 daemon 后建的窗口。
    (when (and (not (eq system-type 'windows-nt))
               (not (display-graphic-p))
               (string-match-p
                "\\`\\(xterm\\|screen\\|tmux\\|rxvt\\|alacritty\\|foot\\|kitty\\)"
                (or (tty-type) "")))
      (xterm-mouse-mode 1)
      (setq xterm-extra-capabilities '(getSelection setSelection)))))

(my-setup-terminal)
(add-hook 'after-make-frame-functions #'my-setup-terminal)

;; 垂直滚动
(global-set-key (kbd "<wheel-up>")   #'scroll-down-line)
(global-set-key (kbd "<wheel-down>") #'scroll-up-line)

;; 左右滚动
;; (global-set-key (kbd "<wheel-left>")  #'scroll-right)
;; (global-set-key (kbd "<wheel-right>") #'scroll-left)

(let ((dir (file-name-directory load-file-name)))
  (load-file (expand-file-name "emacs-packages.el" dir))
  (load-file (expand-file-name "emacs-shell.el" dir))
  (load-file (expand-file-name "emacs-editing.el" dir)))
