#!/bin/zsh -l
set -e
cd -- "${0:A:h}/.."
cd analysis
if [[ ! -f TYO-Arvika-1988.bin || ! -f TYO-Arvika-1988.cnf ]]; then
    echo 'Missing TYO-Arvika-1988.bin or TYO-Arvika-1988.cnf. Unpack first and retain your IRA configuration.' >&2
    exit 1
fi
ira -M68000 -BINARY -CONFIG -A TYO-Arvika-1988.bin TYO-Arvika-1988.s
