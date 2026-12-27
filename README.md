# profiles

wunewww 的 Unix dotfiles。

| Profile | 配置 | 文档 |
| --- | --- | --- |
| Zsh | [rc.d/rc.zsh](rc.d/rc.zsh) | [依赖、安装与快捷键](docs/zsh.md) |
| Emacs | [rc.d/emacs.el](rc.d/emacs.el) | [安装与重载](#emacs) |

准备好 `just`、Zsh 和 Git 后，在项目根目录运行 `just check` 检查依赖和语法。运行 `just install` 引入配置，缺少 Oh My Zsh 时会自动安装。

## Emacs

未找到 Emacs 时跳过此配置。已安装时需要 30.1 或更高版本，可用环境变量 `EMACS` 指定可执行文件路径。

- `just emacs` 检查版本和 Lisp 语法，不加载用户配置。
- `just emacs install` 单独安装，`just install` 同时安装 Zsh 和 Emacs。
- 首次安装会在 `~/.emacs` 写入指向仓库入口的绝对路径。已有配置会保留，请按提示手动合并，移动仓库后需更新路径。
- 正常启动时由 `use-package` 安装所需包，首次启动需要联网。机器专属设置保存在本机的 `custom-local.el`。修改配置后可运行 `M-x my-reload-config`。
- `M-g r` 需要可选的 ripgrep。Eglot 按项目使用已安装的语言服务器。

[MIT License](LICENSE)
