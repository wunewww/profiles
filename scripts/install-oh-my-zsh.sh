#!/bin/sh
set -eu

target="$HOME/.oh-my-zsh"
git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$target"
if [ ! -f "$target/oh-my-zsh.sh" ] || [ ! -r "$target/oh-my-zsh.sh" ]; then
    echo "安装失败，无法读取 $target/oh-my-zsh.sh" >&2
    exit 1
fi
