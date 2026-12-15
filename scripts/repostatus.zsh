#!/usr/bin/env zsh

autoload -U colors && colors
RED=$fg[red]
GREEN=$fg[green]
YELLOW=$fg[yellow]
BLUE=$fg[blue]
RESET=$reset_color

separator="$1"

repo_path="$2"

builtin cd "${repo_path}" 2>/dev/null || exit 0

issues=()

if ! git remote update >/dev/null 2>&1; then
  issues+=("${RED}remote update failed${RESET}")
fi

if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
  staged=$(git diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')
  unstaged=$(git diff --name-only 2>/dev/null | wc -l | tr -d ' ')
  untracked=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')

  (( staged > 0 )) && issues+=("${RED}${staged} staged${RESET}")
  (( unstaged > 0 )) && issues+=("${RED}${unstaged} modified${RESET}")
  (( untracked > 0 )) && issues+=("${RED}${untracked} untracked${RESET}")
fi

stash_count=$(git stash list 2>/dev/null | wc -l | tr -d ' ')
if (( stash_count > 0 )); then
  ext="es"
  if (( stash_count == 1 )); then
    ext=""
  fi
  issues+=("${YELLOW}${stash_count} stash$ext${RESET}")
fi

if git rev-parse --verify @{u} >/dev/null 2>&1; then
  behind_count=$(git rev-list --count ..@{u} 2>/dev/null || echo 0)
  if (( behind_count > 0 )); then
    issues+=("${BLUE}${behind_count} behind${RESET}")
  fi

  ahead_count=$(git rev-list --count @{u}.. 2>/dev/null || echo 0)
  if (( ahead_count > 0 )); then
    issues+=("${GREEN}${ahead_count} ahead${RESET}")
  fi
else
  if [[ -n "$(git log --oneline -1 2>/dev/null)" ]]; then
    issues+=("${YELLOW}no upstream${RESET}")
  fi
fi

if (( ${#issues} == 0 )); then
  issues+=("${GREEN}clean${RESET}")
fi

printf "%s${separator}%s\n" "$repo_path" "${(j: | :)issues}"
