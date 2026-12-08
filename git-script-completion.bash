#!/usr/bin/env bash

_git_update_branch ()
{
  __gitcomp_nl "$(__git_refs)"
}

## List literal local branch names for commands that pass them to git branch.
__gitsetup_branch_names ()
{
  local git_dir
  git_dir="$(__gitdir)" || return
  git --git-dir="$git_dir" for-each-ref --format='%(refname:lstrip=2)' refs/heads/
}

_git_archive_branch ()
{
  __gitcomp_nl "$(__gitsetup_branch_names)"
}

_git_publish ()
{
    # Return remotes (defaults to all of them)
  __gitcomp_nl "$(__git_remotes)"
}

_git_bulk_delete ()
{
  __gitcomp_nl "$(__gitsetup_branch_names)"
}
