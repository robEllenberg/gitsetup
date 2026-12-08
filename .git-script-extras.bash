#!/usr/bin/env bash

# Make this repo's scripts usable: put scripts/ on PATH and load their tab
# completion.
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Add to PATH only if it isn't there already, so re-sourcing ~/.bashrc doesn't
# stack up duplicate entries.
case ":$PATH:" in
    *":$SCRIPTS_DIR/scripts:"*) ;;
    *) export PATH="$PATH:$SCRIPTS_DIR/scripts" ;;
esac

# Completion is loaded from here, not from .git-prompt.bash, so it still works
# where the prompt is skipped (e.g. no __git_ps1 in a container). That's safe:
# the completion functions are only ever called by git's own completion.
# shellcheck source=git-script-completion.bash
source "$SCRIPTS_DIR/git-script-completion.bash"
unset SCRIPTS_DIR
