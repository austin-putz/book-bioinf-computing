#!/usr/bin/env bash
# count_lines.sh: print a file name and its number of lines
printf "%s: %s lines\n" "$(basename "$1")" "$(wc -l < "$1")"
