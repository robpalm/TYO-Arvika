#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
python3 tools/repack.py original/TYO-Arvika-1988 build/TYO-Arvika-2026.bin build/TYO-Arvika-2026
