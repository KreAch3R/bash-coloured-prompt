# coloured-prompt.sh
# System-wide coloured bash prompt (classic ANSI + hex support)
# Authored by KreAch3R | Implemented by Grok (xAI)

# /etc/profile is also read by plain sh: stay POSIX until we know this is interactive bash
[ -n "${BASH_VERSION:-}" ] || return 0
case $- in *i*) ;; *) return 0 ;; esac

[[ ${COLOURED_PROMPT_INSTALLED:-} == 1 ]] && return 0
COLOURED_PROMPT_INSTALLED=1

# Accept only "NN;NN..." SGR codes or #RRGGBB / RRGGBB. Anything else is rejected,
# so nothing from a colour variable can reach PS1 (which bash expands every prompt).
_cp_valid_colour() {
    [[ $1 =~ ^[0-9]{1,3}(;[0-9]{1,3}){0,7}$ || $1 =~ ^#?[0-9A-Fa-f]{6}$ ]]
}

_cp_colour_to_ansi() {
    local c=$1
    if [[ $c =~ ^#?[0-9A-Fa-f]{6}$ ]]; then
        c=${c#\#}
        printf '\[\e[38;2;%d;%d;%dm\]' "0x${c:0:2}" "0x${c:2:2}" "0x${c:4:2}"
    else
        printf '\[\e[%sm\]' "$c"
    fi
}

# Read NAME=value from a file as plain text (never executed). Last assignment wins,
# like bash. Handles optional "export", quotes and trailing comments.
_cp_read_var() {
    local file=$1 name=$2 line val='' re
    re="^[[:space:]]*(export[[:space:]]+)?${name}=(\"([^\"]*)\"|'([^']*)'|([^[:space:]#]*))"
    while IFS= read -r line; do
        [[ $line =~ $re ]] && val=${BASH_REMATCH[3]}${BASH_REMATCH[4]}${BASH_REMATCH[5]}
    done < <(head -c 65536 -- "$file" 2>/dev/null)
    printf '%s' "$val"
}

_force_coloured_prompt() {
    # Run only once: remove only our own entry, leave the rest of PROMPT_COMMAND untouched
    PROMPT_COMMAND=${PROMPT_COMMAND/_force_coloured_prompt; /}
    PROMPT_COMMAND=${PROMPT_COMMAND/; _force_coloured_prompt/}
    [[ $PROMPT_COMMAND == _force_coloured_prompt ]] && PROMPT_COMMAND=

    local hc=${HOSTNAME_COLOR:-} uc=${USERNAME_COLOR:-} rc=${ROOT_COLOR:-}

    # Root via sudo: take the colours from the original user's ~/.bashrc, as text only
    if (( EUID == 0 )) && [[ ${SUDO_USER:-} =~ ^[a-z_][a-z0-9_.-]*\$?$ && $SUDO_USER != root ]]; then
        local entry home user_bashrc v
        entry=$(getent passwd -- "$SUDO_USER") || entry=
        home=$(cut -d: -f6 <<<"$entry")
        user_bashrc=$home/.bashrc
        # Regular files only: a FIFO or device would hang or flood root's shell
        if [[ -n $home && -f $user_bashrc && -r $user_bashrc ]]; then
            v=$(_cp_read_var "$user_bashrc" HOSTNAME_COLOR); [[ -n $v ]] && hc=$v
            v=$(_cp_read_var "$user_bashrc" USERNAME_COLOR); [[ -n $v ]] && uc=$v
            v=$(_cp_read_var "$user_bashrc" ROOT_COLOR);     [[ -n $v ]] && rc=$v
        fi
    fi

    _cp_valid_colour "$hc" || hc='01;32'
    _cp_valid_colour "$uc" || uc=$hc
    _cp_valid_colour "$rc" || rc=$uc

    local USER_COLOR HOST_COLOR RESET
    if (( EUID == 0 )); then
        USER_COLOR=$(_cp_colour_to_ansi "$rc")
    else
        USER_COLOR=$(_cp_colour_to_ansi "$uc")
    fi
    HOST_COLOR=$(_cp_colour_to_ansi "$hc")
    RESET='\[\e[0m\]'

    PS1='${debian_chroot:+($debian_chroot)}'"${USER_COLOR}"'\u'"${HOST_COLOR}"'@\h'"${RESET}"':\[\033[01;34m\]\w\[\033[00m\]\$ '
}

PROMPT_COMMAND="_force_coloured_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
