# Use the local PATH setup when available, otherwise use the bundled copy.
# %N identifies this sourced file, and :A:h:h resolves the repository root.
if [[ -r "$HOME/.local/bin/env" ]]; then
    source "$HOME/.local/bin/env"
else
    source "${${(%):-%N}:A:h:h}/bin/env"
fi

export ZSH="$HOME/.oh-my-zsh"
plugins=(git virtualenv)
# Without ZLE there is no asynchronous prompt redraw.
if [[ ,${INSIDE_EMACS:-}, == *,comint,* ]]; then
    zstyle ':omz:alpha:lib:git' async-prompt no
else
    # Comint cannot render the cursor movement used by timer.
    plugins+=(timer)
    # Show slow commands in gray, then restore the default foreground color.
    TIMER_THRESHOLD=1
    TIMER_PRECISION=1
    # timer counts escape bytes as columns. Move right by their total length
    # (6 for the cursor move and 5 for each color change) to keep right alignment.
    TIMER_FORMAT=$'\e[16C\e[90m[%d]\e[39m'
fi
source "$ZSH/oh-my-zsh.sh"

# Custom prompt
setopt PROMPT_SUBST

# Show a green percent sign on success or a red exit code on failure.
prompt_symbol='%(?.%F{green}%%.%F{red}[%?]%%)%f'

# Comint edits the command in Emacs. Match a comma-delimited marker
# so term-mode and vterm keep their usual ZLE and prompt behavior.
if [[ ,${INSIDE_EMACS:-}, == *,comint,* ]]; then
    unsetopt ZLE PROMPT_SP PROMPT_CR
    ZSH_THEME_VIRTUALENV_PREFIX=' %F{yellow}('
    ZSH_THEME_VIRTUALENV_SUFFIX=')%f'
    PROMPT='%F{blue}$(prompt_relative_path)%f %B%F{cyan}on %m%f%b'
    function emacs_git_prompt() {
        local info
        info=$(git_prompt_info)
        [[ -z $info ]] || print -rn -- " $info"
    }
    PROMPT+='$(emacs_git_prompt)$(virtualenv_prompt_info)'" $prompt_symbol "
    RPROMPT=''
elif [[ -n ${TMUX:-} ]] && (( $+commands[tmux] )); then
    PROMPT="$prompt_symbol "
else
    PROMPT='%F{blue}$(prompt_relative_path)%f %B%F{cyan}on %m%f%b'
    PROMPT+=' $(git_prompt_info)'$'\n'"$prompt_symbol "

    ZSH_THEME_VIRTUALENV_PREFIX='%F{yellow}('
    ZSH_THEME_VIRTUALENV_SUFFIX=')%f'
    RPROMPT='$(virtualenv_prompt_info)'
fi
export VIRTUAL_ENV_DISABLE_PROMPT=1

# Prefer a repository-relative path, then a home-relative or absolute path.
function prompt_relative_path() {
    local root
    root=$(git rev-parse --show-toplevel 2>/dev/null) || root=''

    if [[ -n $root && ( $PWD == "$root" || $PWD == "$root"/* ) ]]; then
        print -r -- "${root:t}${PWD#$root}"
    elif [[ $PWD == "$HOME" || $PWD == "$HOME"/* ]]; then
        print -r -- "~${PWD#$HOME}"
    else
        print -r -- "$PWD"
    fi
}

# Keyboard Shortcuts
if [[ ,${INSIDE_EMACS:-}, != *,comint,* ]]; then
    if (( $+commands[sudo] )); then
        # Alt+s - Prefix current command with sudo
        sudo_prefix_line() {
            if [[ $BUFFER != sudo\ * ]]; then
                BUFFER="sudo $BUFFER"
                CURSOR=${#BUFFER}
            fi
        }
        zle -N sudo_prefix_line
        bindkey '^[s' sudo_prefix_line
    fi

    if (( $+commands[ls] )); then
        # Alt+l - Preview current directory with ls
        ls_preview() {
            local saved_buffer=$BUFFER
            local saved_cursor=$CURSOR

            zle clear-screen
            ls -l
            echo

            BUFFER=$saved_buffer
                CURSOR=$saved_cursor
            zle redisplay
        }
        zle -N ls_preview
        bindkey '^[l' ls_preview
    fi

    if (( $+commands[less] )); then
        # Alt+p - Pipe current command to less
        pipe_to_less() {
            BUFFER="$BUFFER | less"
        }
        zle -N pipe_to_less
        bindkey '^[p' pipe_to_less
    fi

    # Check the first word because the editor setting may include flags.
    if command -v "${${(z)${VISUAL:-${EDITOR:-vi}}}[1]}" >/dev/null; then
        # Alt+e - Edit current command in external editor
        autoload -Uz edit-command-line
        zle -N edit-command-line
        edit-command-line-and-redraw() {
            zle edit-command-line
            zle reset-prompt
        }
        zle -N edit-command-line-and-redraw
        bindkey '^[e' edit-command-line-and-redraw
    fi
fi

# Command history
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY       # 记录时间戳和耗时
setopt SHARE_HISTORY          # 多终端实时共享历史
setopt HIST_IGNORE_DUPS       # 忽略连续重复
setopt HIST_IGNORE_SPACE      # 空格开头的命令不入历史
