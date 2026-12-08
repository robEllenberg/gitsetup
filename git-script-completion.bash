#!/usr/bin/env bash

_git_update_branch ()
{
  __gitcomp_nl "$(__git_refs)"
}

_git_archive_branch ()
{
  __gitcomp_nl "$(__git_heads)"
}

_git_publish ()
{
    # Return remotes (defaults to all of them)
  __gitcomp_nl "$(__git_remotes)"
}

_git_bulk_delete ()
{
  __gitcomp_nl "$(__git_heads)"
}
