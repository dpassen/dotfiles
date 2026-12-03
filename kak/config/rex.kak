# https://www.superlogical.com/rex
# ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾

provide-module rex %{

evaluate-commands %sh{
    [ -z "${kak_opt_windowing_modules}" ] || [ "$TERM_PROGRAM" = "rex" ] || echo 'fail Rex not detected'
}

define-command -hidden -params 2.. rex-terminal-impl %{
    nop %sh{
        placement="$1"
        shift
        if [ -n "$kak_client_env_REX_BLOCK" ]; then
            set -- -b "$kak_client_env_REX_BLOCK" -- "$@"
        else
            set -- -- "$@"
        fi
        case "$placement" in
            window) rex run --shell=none --env PATH --env TMPDIR --cwd "$PWD" "$@" ;;
            *)      rex split --split="$placement" --shell=none --env PATH --env TMPDIR --cwd "$PWD" "$@" ;;
        esac >/dev/null 2>&1 </dev/null
    }
}

define-command rex-terminal-vertical -params 1.. -docstring '
rex-terminal-vertical <program> [<arguments>]: split the client''s block, new block on the right' %{
    rex-terminal-impl right %arg{@}
}
complete-command rex-terminal-vertical shell

define-command rex-terminal-horizontal -params 1.. -docstring '
rex-terminal-horizontal <program> [<arguments>]: split the client''s block, new block below' %{
    rex-terminal-impl below %arg{@}
}
complete-command rex-terminal-horizontal shell

define-command rex-terminal-tab -params 1.. -docstring '
rex-terminal-tab <program> [<arguments>]: open the program in a new Rex window' %{
    rex-terminal-impl window %arg{@}
}
complete-command rex-terminal-tab shell

define-command rex-terminal-window -params 1.. -docstring '
rex-terminal-window <program> [<arguments>]: open the program in a new Rex window' %{
    rex-terminal-impl window %arg{@}
}
complete-command rex-terminal-window shell

define-command rex-focus -params ..1 -docstring '
rex-focus [<client>]: focus the given client
If no client is passed then the current one is used' %{
    evaluate-commands %sh{
        if [ $# -eq 1 ]; then
            printf "evaluate-commands -client '%s' focus\n" "$1"
        elif [ -n "$kak_client_env_REX_BLOCK" ]; then
            rex focus "$kak_client_env_REX_BLOCK" >/dev/null 2>&1 </dev/null
        fi
    }
}
complete-command -menu rex-focus client

alias global focus rex-focus

}
