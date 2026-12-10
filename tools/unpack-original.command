#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
python3 tools/unpack.py original/TYO-Arvika-1988 analysis/TYO-Arvika-1988.bin
