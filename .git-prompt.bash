#!/bin/bash
####################################################################
# Custom prompt: add git information and color by login type
####################################################################
# shellcheck disable=SC2016  # PS1 pieces are single-quoted on purpose: they must expand at display time

# Find git's prompt helper (__git_ps1). Distros ship it in different places,
# and some only load it through bash-completion, so look in the usual spots
# rather than depending on what the shell happened to load.
if ! declare -F __git_ps1 >/dev/null; then
    for _helper in \
        /usr/lib/git-core/git-sh-prompt \
        /usr/share/git-core/contrib/completion/git-prompt.sh \
        /usr/share/git/completion/git-prompt.sh \
        /etc/bash_completion.d/git-prompt \
        /usr/local/etc/bash_completion.d/git-prompt.sh \
        /opt/homebrew/etc/bash_completion.d/git-prompt.sh \
        /Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh
    do
        if [ -r "$_helper" ] ; then
            # shellcheck source=/dev/null
            source "$_helper"
            break
        fi
    done
    unset _helper
fi

# Still nothing (e.g. in a container): leave the prompt alone instead of
# printing "__git_ps1: command not found" every time.
declare -F __git_ps1 >/dev/null || return 0

# shellcheck disable=SC2034  # read by __git_ps1
GIT_PS1_SHOWDIRTYSTATE=true
# Also flag untracked files. This scans for them on every prompt, which can be
# slow in very large repos: turn it off for one with
# "git config bash.showUntrackedFiles false".
# shellcheck disable=SC2034  # read by __git_ps1
GIT_PS1_SHOWUNTRACKEDFILES=true

# Wrapper around __git_ps1 that restyles its status flags: bold, and "U" for
# untracked files instead of git's hard-coded "%", e.g. " (main *+U|MERGING)".
# Colour is untouched (the PS1 below makes the whole segment red); bold is
# switched off again with SGR 22 so it doesn't disturb that colour. \001 and
# \002 mark the escapes as non-printing, the same job \[ \] do in PS1 (which
# can't be used in command-substitution output), so line editing keeps the
# right cursor position. Output that doesn't look like "(branch flags...)"
# is passed through unchanged.
__gitsetup_ps1() {
    local s flags re='^( \([^ ]+) ([*+$%]+)(.*)$'
    s=$(__git_ps1)
    if [[ $s =~ $re ]]; then
        flags=${BASH_REMATCH[2]//\%/U}
        printf '%s %s%s' "${BASH_REMATCH[1]}" $'\001\e[1m\002'"$flags"$'\001\e[22m\002' "${BASH_REMATCH[3]}"
    else
        printf '%s' "$s"
    fi
}

# Note: sudo/su typically strip SSH_CONNECTION, so ssh+root may look like local root
if [ "$SSH_CONNECTION" = "" ] ; then
    CONN=lcl
else
    CONN=ssh
fi

# Check for root access. $EUID rather than whoami: no fork at startup, no
# hard-coded /usr/bin path, and it doesn't assume the account is named "root".
if [ "$EUID" -eq 0 ] ; then
  USR=priv
else
  USR=nopriv
fi

# Keep the parts of the distro's default prompt that matter, instead of
# overwriting PS1 wholesale: the chroot/container name, and the window title
# in xterm-like terminals.
PS1_CHROOT='${debian_chroot:+($debian_chroot)}'
case "$TERM" in
    xterm*|rxvt*) PS1_TITLE='\[\e]0;'$PS1_CHROOT'\u@\h: \w\a\]' ;;
    *)            PS1_TITLE='' ;;
esac

#Default prompt with git info
PS1_SUFFIX=':\[\033[1;34m\]\w\[\033[31m\]$(__gitsetup_ps1)\[\033[00m\]\$ '

#Color of user@host by login type
USERHOST_COLOR='\[\033[00m\]'
if [ "$CONN" = lcl ] && [ "$USR" = priv ] ; then
    USERHOST_COLOR='\[\033[31m\]'
elif [ "$CONN" = ssh ] && [ "$USR" = nopriv ] ; then
    USERHOST_COLOR='\[\033[32m\]'
elif [ "$CONN" = ssh ] && [ "$USR" = priv ] ; then
    USERHOST_COLOR='\[\033[35m\]'
fi

PS1=$PS1_TITLE$PS1_CHROOT$USERHOST_COLOR'\u@\h\[\033[00m\]'$PS1_SUFFIX

# PS1 is fully built, so don't leave our helper variables behind in the user's
# interactive shell. (GIT_PS1_SHOWDIRTYSTATE stays: __git_ps1 reads it on every
# prompt.) Tab completion for the scripts is loaded by .git-script-extras.bash.
unset CONN USR PS1_CHROOT PS1_TITLE PS1_SUFFIX USERHOST_COLOR
