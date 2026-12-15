#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
# Historical reference only; never overwrite build/TYO-Arvika-2026.
python3 tools/build_restored.py --pack "$@"
