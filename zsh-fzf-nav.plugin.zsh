export _FZF_NAV_SCRIPTS="${0:A:h}/scripts"
source "$_FZF_NAV_SCRIPTS/target.zsh"

function _fzf-nav {

  local fd_options
  local rg_options
  local rg_separator
  local rg_reload
  local rg_reload_quoted

  _FZF_NAV_BECOME_TMP="/tmp/zsh-fzf-nav.$$.out"

  _FZF_NAV_PREVIEW="${FZF_NAV_PREVIEW:-${_FZF_NAV_SCRIPTS}/preview.zsh}"

  _FZF_NAV_SEPARATOR=${FZF_NAV_SEPARATOR:-◇}
  if [[ "${parameters[FZF_NAV_FD_OPTS]-}" == array* ]]; then
    fd_options="${(j: :)${(@q)FZF_NAV_FD_OPTS}}"
  else
    fd_options="${FZF_NAV_FD_OPTS:-}"
  fi
  if [[ "${parameters[FZF_NAV_RG_OPTS]-}" == array* ]]; then
    rg_options="${(j: :)${(@q)FZF_NAV_RG_OPTS}}"
  else
    rg_options="${FZF_NAV_RG_OPTS:-}"
  fi
  rg_separator="${(q)_FZF_NAV_SEPARATOR}"
  rg_reload="reload:if [ -n \"\$FZF_QUERY\" ]; then rg ${rg_options} --line-number --with-filename --field-match-separator=${rg_separator} -- \"\$FZF_QUERY\"; fi"
  rg_reload_quoted="${(q)rg_reload}"

  _FZF_NAV_MODE_FIND="
  if [[ \$FZF_INPUT_LABEL =~ Search ]]; then
    flag='--type=directory'
    label='󰥨 Directories'
  elif [[ \$FZF_INPUT_LABEL =~ Directories ]]; then
    flag='--type=file'
    label='󰱼 Files'
  else
    flag='--type=file --type=directory --type=block-device --type=char-device --type=socket --type=pipe'
    label='󱈇 Search'
  fi

  echo \"change-input-label( \$label )+reload:fd ${fd_options} \$flag\"
  "

  _FZF_NAV_GITDIRS="fd ${fd_options} --hidden --no-ignore --type=dir '^\.git$' '.' --exec echo '{//}'"
  _FZF_NAV_STATUS_GITDIRS="fd ${fd_options} --hidden --no-ignore --type=dir '^\.git$' '.' --format '{//}'"

  _FZF_NAV_MODE_GIT="
    if [[ \$FZF_INPUT_LABEL =~ Git ]]; then
      cmd=\"${_FZF_NAV_STATUS_GITDIRS} | '$_FZF_NAV_SCRIPTS/gitstatus.zsh' '$_FZF_NAV_SEPARATOR'\"
      label='󱝩 Status'
    else
      cmd=\"$_FZF_NAV_GITDIRS\"
      label='󱝩 Git'
    fi
    echo \"change-input-label( \$label )+reload:\$cmd\"
  "

  fzf \
    --ansi \
    --scheme=path \
    --delimiter="$_FZF_NAV_SEPARATOR" \
    --header="\
↵:Exit+CD+Open ^O:Open ^D:Detach ^U:User ^F:Find ^R:Grep ^G:Git ^T:User" \
    --preview="$_FZF_NAV_PREVIEW {1} {2}" \
    --bind="focus:transform:echo \"change-preview-label( \$(basename {1}) )\"" \
    --bind="ctrl-f,start:transform:$_FZF_NAV_MODE_FIND" \
    --bind="ctrl-r:change-input-label( 󱎸 Grep )+reload:if [ -n {q} ]; then rg ${rg_options} --line-number --with-filename --field-match-separator=${rg_separator} -- {q}; fi" \
    --bind="change:transform:if [[ \$FZF_INPUT_LABEL =~ Grep ]]; then printf '%s\\n' ${rg_reload_quoted}; fi" \
    --bind="ctrl-g:transform:$_FZF_NAV_MODE_GIT" \
    --bind="ctrl-t:change-input-label( 󰺄 User )+reload:$FZF_NAV_USER_MODE" \
    --bind="ctrl-o:execute:$_FZF_NAV_SCRIPTS/open.zsh $FZF_NAV_OPEN {1}" \
    --bind="ctrl-d:execute:$_FZF_NAV_SCRIPTS/detach.zsh $FZF_NAV_TERMCMD $_FZF_NAV_SCRIPTS/open.zsh $FZF_NAV_OPEN {1}" \
    --bind="ctrl-u:execute:$_FZF_NAV_SCRIPTS/open.zsh $FZF_NAV_USER_OPEN {1} {2}" \
    --bind="enter:become:$_FZF_NAV_SCRIPTS/become.zsh {1} {2} \"$_FZF_NAV_BECOME_TMP\""

  if [[ -f "$_FZF_NAV_BECOME_TMP" ]]; then
    {
      IFS= read -r file
      IFS= read -r line
    } <"$_FZF_NAV_BECOME_TMP"
    rm "$_FZF_NAV_BECOME_TMP"
    if [[ -f "$file" ]] || [[ -d "$file" ]]; then
      _fzf-nav_resolve_target "$file"
      builtin cd -- "$_FZF_NAV_CWD" || return
      file="$_FZF_NAV_TARGET"
      file=$(printf %q "$file")
      BUFFER="$FZF_NAV_OPEN $file $line"
      zle accept-line
    fi
  fi

}
zle -N _fzf-nav
