default:
    @just --list

# 检查必需的 Zsh 及配置语法
zsh:
    @command -v zsh >/dev/null || { echo "缺少必需命令 zsh" >&2; exit 1; }
    @zsh -fn rc.d/rc.zsh
    @zsh -fn rc.d/login.zsh
    @zsh -fn bin/env

# 检查必需的 Git
git:
    @command -v git >/dev/null || { echo "缺少必需命令 git" >&2; exit 1; }

# 检查 Oh My Zsh，仅在安装时克隆
oh-my-zsh mode="check": zsh git
    #!/bin/sh
    set -eu
    target="$HOME/.oh-my-zsh"
    if [ -f "$target/oh-my-zsh.sh" ] && [ -r "$target/oh-my-zsh.sh" ]; then
        exit 0
    fi
    if [ -e "$target" ] || [ -L "$target" ]; then
        echo "无法读取 $target/oh-my-zsh.sh，请检查已有安装" >&2
        exit 1
    fi
    if [ {{quote(mode)}} = install ]; then
        sh scripts/install-oh-my-zsh.sh
    else
        echo "未安装 Oh My Zsh，运行 just install 时将自动安装"
    fi

# 只读检查 Lisp，安装时写入入口。第三方包由 Emacs 启动时安装。
emacs mode="check":
    #!/bin/sh
    set -eu
    editor_bin="${EMACS:-emacs}"
    if ! command -v "$editor_bin" >/dev/null; then
        echo "未找到 $editor_bin，跳过 Emacs 配置"
        exit 0
    fi
    PROFILE_MODE={{quote(mode)}} "$editor_bin" -Q --batch -l scripts/emacs-profile.el

# 只检查，不修改本机配置
check: oh-my-zsh emacs

# 安装 Emacs 和 Zsh 配置
install: (oh-my-zsh "install") (emacs "install")
    #!/usr/bin/env zsh
    set -eu
    login_target=${ZDOTDIR:-$HOME}/.zlogin
    login_profile=$PWD/rc.d/login.zsh
    if [[ ! -s $login_target && ! -L $login_target ]]; then
        print -r -- "source ${(q)login_profile}" >> "$login_target"
        print -r -- "已更新 $login_target"
    else
        print -r -- "保留已有的 $login_target，请按需引入 $login_profile"
    fi

    target=${ZDOTDIR:-$HOME}/.zshrc
    profile=$PWD/rc.d/rc.zsh
    # Quote the absolute path so spaces and shell metacharacters survive sourcing.
    line="source ${(q)profile}"
    if [[ -f $target ]]; then
        while IFS= read -r entry || [[ -n $entry ]]; do
            if [[ $entry == "$line" || $entry == "source \"$profile\"" ]]; then
                print -r -- "已引入配置，跳过 $target"
                exit 0
            fi
        done < "$target"
    fi
    [[ ! -s $target ]] || print >> "$target"
    print -r -- "$line" >> "$target"
    print -r -- "已更新 $target"

