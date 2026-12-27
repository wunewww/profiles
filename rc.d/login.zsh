#!/usr/bin/zsh
# .zlogin

# Display a fun greeting on interactive shell startup if required tools are available

show_greeting() (
    case "$-" in
	*i*)
	    command -v cowsay >/dev/null || return 0
	    command -v lolcat >/dev/null || return 0

	    # Resolve the sourced profile path before entering command substitution.
	    local helper="${${(%):-%x}:A:h:h}/bin/last_login_time.py"
	    greeting=$(python3 "$helper") || return 0

	    printf "%s\n\nWelcome back!\n" "${greeting}" | cowsay | lolcat -F 0.3
	    ;;
	*)
	    return
	    ;;
    esac
)

show_greeting
