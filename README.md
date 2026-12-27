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

### M-x shell

从 TRAMP 目录（如 `/sshx:limadev:~/`）运行 `M-x shell`，选择远端 `/bin/zsh`。远端也需要加载本仓库的 Zsh 配置。Comint 中关闭 ZLE，单行彩色提示符依次显示路径、主机、Git 状态、虚拟环境和退出状态。

| shell-mode 快捷键 | 操作 |
| --- | --- |
| M-s | 给当前输入加 sudo 前缀 |
| M-l | 在另一窗口用 Dired 浏览当前目录 |
| C-c p | 用 View 模式浏览上一条命令的输出，按 q 退出。M-p / M-n 浏览上一条 / 下一条历史命令 |
| M-e | 单独编辑当前输入，C-c C-c 放回命令行但不执行，C-c C-k 取消 |

[MIT License](LICENSE)
