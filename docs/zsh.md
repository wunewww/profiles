# Zsh

## 安装

先安装 `just`、Zsh 和 Git。缺少 Zsh 或 Git 时，检查和安装都会报错。在项目根目录运行以下命令。

```sh
just check
just install
```

`just check` 只检查依赖和配置语法。若尚未安装 Oh My Zsh，`just install` 会调用 [安装脚本](../scripts/install-oh-my-zsh.sh)，用 Git 将官方仓库浅克隆到 `~/.oh-my-zsh`。已有目录中的入口文件缺失或不可读时，安装会报错并保留该目录。检查或克隆失败时不会写入 `.zshrc`。

安装会在 `~/.zshrc` 末尾追加一行 `source`，指向项目内 [rc.d/rc.zsh](../rc.d/rc.zsh) 的绝对路径。如果已导出 `ZDOTDIR`，则使用该目录下的 `.zshrc`。重复运行会跳过已写入的行。

`just install` 会在缺失或为空的普通 `.zlogin` 中引入 [登录问候](../rc.d/login.zsh)，同样遵循 `ZDOTDIR`。已有内容或符号链接会保留。迁移时，将原问候代码替换为 `source /绝对路径/profiles/rc.d/login.zsh`。交互式登录时，`cowsay` 和 `lolcat` 展示 [Python 脚本](../bin/last_login_time.py) 从 macOS `last --libxo json` 读取的登录信息，无需复制脚本。

新开终端即可生效。移动项目或卸载前，先从 `.zshrc` 和 `.zlogin` 删除对应的 `source` 行。

## 提示符与快捷键

启动时优先加载 `~/.local/bin/env`，缺失时使用仓库中的 [bin/env](../bin/env)。

普通终端显示当前路径和主机名。Oh My Zsh 的 git 和 virtualenv 插件提供 Git 信息和当前 Python 虚拟环境。在 tmux 会话中且能找到 tmux 命令时使用精简提示符。命令失败时，提示符会显示退出码。

仅在对应命令可用时绑定下列快捷键。外部编辑器依次取自 `VISUAL`、`EDITOR`，默认使用 `vi`。

| 快捷键 | 操作 |
| --- | --- |
| Alt+s | 给当前命令加上 sudo 前缀 |
| Alt+l | 用 ls -l 预览当前目录，保留输入 |
| Alt+p | 在命令末尾追加管道，交给 less 分页 |
| Alt+e | 用外部编辑器编辑当前命令 |
