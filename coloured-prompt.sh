# coloured-prompt.sh
# System-wide coloured bash prompt (classic ANSI + hex support)
# Authored by KreAch3R | Implemented by Grok (xAI)
#
# Colours come from the environment only: set HOSTNAME_COLOR (and optionally
# USERNAME_COLOR, ROOT_COLOR) in /etc/environment. PAM loads that file at every
# login (ssh, console, su -, sudo -i), so root gets the same colours with no
# file reading here.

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

_force_coloured_prompt() {
    # Run only once: remove only our own entry, leave the rest of PROMPT_COMMAND untouched
    PROMPT_COMMAND=${PROMPT_COMMAND/_force_coloured_prompt; /}
    PROMPT_COMMAND=${PROMPT_COMMAND/; _force_coloured_prompt/}
    [[ $PROMPT_COMMAND == _force_coloured_prompt ]] && PROMPT_COMMAND=

    local hc=${HOSTNAME_COLOR:-} uc=${USERNAME_COLOR:-} rc=${ROOT_COLOR:-}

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
