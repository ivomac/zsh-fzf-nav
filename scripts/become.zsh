#!/usr/bin/env zsh

line=''
if [[ "$2" =~ ^[0-9]+$ ]]; then
  line="$2"
fi

printf "%s\n%s" "$1" "$line" > "$3"
