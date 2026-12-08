#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s <bitwarden-item-id>\n' "${0##*/}"
  printf 'Run bw login first and use an active ssh-agent.\n'
}

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  usage
  exit 0
fi
if [[ $# != 1 || -z $1 || $1 == -* ]]; then
  usage >&2
  exit 2
fi

# ssh-add returns 1 for an accessible agent with no keys.
agent_status=0
ssh-add -l >/dev/null 2>&1 || agent_status=$?
if (( agent_status > 1 )); then
  printf 'No accessible ssh-agent. Start one in your shell and retry.\n' >&2
  exit 1
fi

if [[ -z ${BW_SESSION:-} ]]; then
  BW_SESSION=$(bw unlock --raw)
fi
if [[ -z $BW_SESSION ]]; then
  printf 'Bitwarden did not return an unlock session.\n' >&2
  exit 1
fi

if ! private_key=$(BW_SESSION="$BW_SESSION" bw get item "$1" |
  jq -er '.sshKey.privateKey | strings | select(length > 0)'); then
  printf 'Could not retrieve an SSH private key from the Bitwarden item.\n' >&2
  exit 1
fi

printf '%s\n' "$private_key" | ssh-add -
