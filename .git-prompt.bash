#!/bin/bash
####################################################################
# Custom prompt: add git information and color by login type
####################################################################

# Leave the prompt alone where git's prompt helper isn't available (e.g. in
# containers), instead of printing "__git_ps1: command not found" every time.
declare -F __git_ps1 >/dev/null || return 0

# shellcheck disable=SC2034  # read by __git_ps1
GIT_PS1_SHOWDIRTYSTATE=true

if [ "$SSH_CONNECTION" = "" ] ; then
    CONN=lcl
else
    CONN=ssh
fi

# Check for root access
if [ "$(/usr/bin/whoami)" = "root" ] ; then
  USR=priv
else
  USR=nopriv
fi

#Default prompt with git info
# shellcheck disable=SC2016  # \w and __git_ps1 must expand at display time
PS1_SUFFIX=':\[\033[1;34m\]\w\[\033[31m\]$(__git_ps1)\[\033[00m\]\$ '

#Setup custom-colored prompts
if [ "$CONN" = lcl ] && [ "$USR" = nopriv ] ; then
    PS1='\[\033[00m\]\u@\h\[\033[00m\]'$PS1_SUFFIX
elif [ "$CONN" = lcl ] && [ "$USR" = priv ] ; then
    PS1='\[\033[31m\]\u@\h\[\033[00m\]'$PS1_SUFFIX
elif [ "$CONN" = ssh ] && [ "$USR" = nopriv ] ; then
    PS1='\[\033[32m\]\u@\h\[\033[00m\]'$PS1_SUFFIX
elif [ "$CONN" = ssh ] && [ "$USR" = priv ] ; then
    PS1='\[\033[35m\]\u@\h\[\033[00m\]'$PS1_SUFFIX
fi

# shellcheck source=git-script-completion.bash
source "$(dirname "${BASH_SOURCE[0]}")/git-script-completion.bash"
