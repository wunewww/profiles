# Emacs

默认使用 UTF-8 / LF，配色为 Catppuccin Frappé。Vertico 和 Orderless 提供补全，Consult 用于搜索。项目中有可用的语言服务器时自动启动 Eglot。

`M-x eshell` 使用原生提示符和键位，历史容量为 10,000 条，连续相同的命令只记一次。

## 安装与重载

未找到 Emacs 时跳过此配置。已安装时需要 30.1 或更高版本，可用环境变量 `EMACS` 指定可执行文件路径。

- `just emacs` 检查版本和 Lisp 语法，不加载用户配置。
- `just emacs install` 单独安装，`just install` 同时安装 Zsh 和 Emacs。
- 首次安装会在 `~/.emacs` 写入指向仓库入口的绝对路径。已有配置会保留，请按提示手动合并，移动仓库后需更新路径。
- 正常启动时由 `use-package` 安装所需包，首次启动需要联网。机器专属设置保存在本机的 `custom-local.el`。修改配置后可运行 `M-x my-reload-config`。

## 自定义键位

| 范围 | 按键 | 操作 |
| --- | --- | --- |
| 全局 | `C-,` | 设置标记，给输入法留出 `C-SPC` |
| 全局 | `C-u C-,` / `C-u C-.` | 在当前缓冲区的标记环中跳到上一个 / 下一个标记 |
| 全局 | `M-w` / `C-;` | 复制选区或当前行 / 切换注释 |
| 全局 | `M-g l` / `M-g r` | 搜索当前缓冲区 / 用 ripgrep 搜索目录（需安装 `rg`） |
| 全局 | `C-x x g` | 从磁盘重新读取当前文件 |
| 全局 | 滚轮上 / 下 | 每次滚动一行 |
| Vertico | `M-?` / `M-TAB` / `M-RET` | 补全帮助 / 补全 / 强制补全并退出 |
| Eglot | `C-c d` / `C-c h` | 跳转到定义 / 显示文档 |
| Eglot | `C-c r` / `C-c o` | 重命名 / 整理导入 |
| Eglot | `C-c t` / `C-c T` | 格式化选区或缓冲区 / 格式化整个缓冲区 |
