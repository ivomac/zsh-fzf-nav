#!/usr/bin/env zsh

source "${0:A:h}/target.zsh"

open="$1"
_fzf-nav_resolve_target "$2"
shift 2

exec zsh -ic 'builtin cd -- "$1" || exit; shift; exec "$@"' zsh \
  "$_FZF_NAV_CWD" "$open" "$_FZF_NAV_TARGET" "$@"
