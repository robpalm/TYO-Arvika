#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
cmp analysis/TYO-Arvika-1988.bin build/TYO-Arvika-2026.bin
echo 'OK: Binaries are identical'
