#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
python3 tools/build_restored.py "$@"
