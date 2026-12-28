;; -*- lexical-binding: t; -*-
;; Run with emacs -Q --batch. Read forms without starting package management.
(when (version< emacs-version "30.1")
  (error "Emacs 30.1 or newer is required"))

(dolist (file '("rc.d/emacs.el" "rc.d/emacs-packages.el" "rc.d/emacs-shell.el"
                "rc.d/emacs-editing.el"))
  (with-temp-buffer
    (insert-file-contents file)
    (emacs-lisp-mode)
    (check-parens)
    (goto-char (point-min))
    (while (progn (forward-comment (point-max)) (not (eobp)))
      (read (current-buffer)))))

(when (equal (getenv "PROFILE_MODE") "install")
  (let* ((target (expand-file-name "~/.emacs"))
         ;; Print a Lisp string literal so paths with quotes and spaces work.
         (line (format ";; -*- lexical-binding: t; -*-\n(load-file %S)\n" (expand-file-name "rc.d/emacs.el")))
         (existing (seq-find (lambda (path)
                               (or (file-exists-p path) (file-symlink-p path)))
                             (mapcar #'expand-file-name
                                     '("~/.emacs" "~/.emacs.el" "~/.emacs.d/init.el"
                                       "~/.config/emacs/init.el")))))
    (cond
     ((and existing (equal existing target) (file-regular-p target)
           (with-temp-buffer (insert-file-contents target) (equal (buffer-string) line)))
      (message "已引入配置，跳过 %s" target))
     (existing
      (message "保留已有配置 %s，若要手动引入请使用：%s" existing line))
     (t
      (write-region line nil target nil nil nil 'excl)
      (message "已创建 %s" target)))))
