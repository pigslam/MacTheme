#!/usr/bin/env bash
set -euo pipefail
cd "${HOME:?}"
for file in .inputrc .bashrc; do
  if [[ -L $file || ( -e $file && ! -f $file ) ]]; then
    echo "Review $HOME/$file manually" >&2
    exit 1
  fi
done
if [[ -n ${INPUTRC:-} && $INPUTRC != "$HOME/.inputrc" ]]; then
  echo 'Custom INPUTRC detected. Review it manually.' >&2
  exit 1
fi
pref='set enable-bracketed-paste on'
if [[ ! -s .inputrc || $(cat .inputrc) == "$pref" ]]; then
  printf '%s\n' '$include /etc/inputrc' "$pref" > .inputrc
elif [[ $(tail -n 1 .inputrc) != "$pref" ]]; then
  printf '\n%s\n' "$pref" >> .inputrc
fi
if ! grep -qFx '# Josh shell colors' ~/.bashrc 2>/dev/null; then
    cat >> ~/.bashrc <<'BASHRC'

# Josh shell colors
if [[ $- == *i* && $TERM != dumb ]]; then
    if (( EUID == 0 )); then
        PS1='\[\e[1;31m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
    else
        PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
    fi
    alias ls >/dev/null 2>&1 || alias ls='ls --color=auto'
    alias grep >/dev/null 2>&1 || alias grep='grep --color=auto'
fi
BASHRC
fi
echo 'Open a fresh Bash session to use the settings.'
