#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
# Generate separately: never overwrite the working source.
python3 tools/restore-source.py  \
  --vasm "$HOME/Developer/amiga/tools/bin/vasmm68k_mot" \
    analysis/TYO-Arvika-1988.s  \
    build/restored-original "$@"

