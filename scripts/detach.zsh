#!/usr/bin/env zsh

term="$1"
shift

"$term" -e "$@" &>/dev/null & disown
