#!/usr/bin/env bash
set -euo pipefail
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
case ${1:-} in
  -h|--help) echo "Usage: bash scripts/setup.sh [--shell-only]"; exit 0 ;;
esac
if (( $# > 1 )) || [[ -n ${1:-} && $1 != --shell-only ]]; then
  echo "Use --shell-only or no options. For theme flags use deploy-mactahoe.sh." >&2
  exit 2
fi

bash "$dir/setup-bash.sh"
if [[ ${1:-} == --shell-only ]]; then exit 0; fi

desktop=${XDG_CURRENT_DESKTOP:-${XDG_SESSION_DESKTOP:-}}
if [[ -n ${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-} ||
      -z ${WAYLAND_DISPLAY:-}${DISPLAY:-} ||
      ${XDG_SESSION_TYPE:-} == tty ||
      :${desktop^^}: != *:GNOME:* ]]; then
  echo 'Skipping desktop setup. No local GNOME session detected.'
  exit 0
fi
exec bash "$dir/deploy-mactahoe.sh"
