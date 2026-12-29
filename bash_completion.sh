#!/usr/bin/env bash

_awsctx_completion() {
  if [[ $COMP_CWORD -eq 1 || ( $COMP_CWORD -eq 2 && ${COMP_WORDS[1]} == -u ) ]]; then
    # Not 'compgen -W', because it would run commands found in profile names
    local cur=${COMP_WORDS[COMP_CWORD]} profile
    COMPREPLY=()
    while IFS= read -r profile; do
      [[ $profile == "$cur"* ]] && COMPREPLY+=("$(printf '%q' "$profile")")
    done < <(aws configure list-profiles)
  fi
}

complete -F _awsctx_completion awsctx
