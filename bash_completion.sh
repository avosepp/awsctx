#!/usr/bin/env bash

_awsctx_completion() {
  if [[ $COMP_CWORD -eq 1 || ( $COMP_CWORD -eq 2 && ${COMP_WORDS[1]} == -u ) ]]; then
    COMPREPLY=($(compgen -W "$(aws configure list-profiles)" -- "${COMP_WORDS[COMP_CWORD]}"))
  fi
}

complete -F _awsctx_completion awsctx
