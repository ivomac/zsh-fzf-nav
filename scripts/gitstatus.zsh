#!/usr/bin/env zsh

max_repos="${2:-1000}"
processor_count=$(getconf _NPROCESSORS_ONLN)
worker_count=$(( 2 * processor_count ))
(( worker_count > 16 )) && worker_count=16

{
  repo_count=0
  while IFS= read -r repo_path; do
    printf '%s\0' "$repo_path"
    repo_count=$((repo_count + 1))
    if (( repo_count >= max_repos )); then
      break
    fi
  done
} | xargs -0 -r -n 1 -P "$worker_count" "${0:A:h}/repostatus.zsh" "$1"
