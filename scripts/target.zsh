function _fzf-nav_resolve_target {
  _FZF_NAV_TARGET="${1:A}"
  if [[ -d "$_FZF_NAV_TARGET" ]]; then
    _FZF_NAV_CWD="$_FZF_NAV_TARGET"
  else
    _FZF_NAV_CWD="${_FZF_NAV_TARGET:h}"
  fi
}
