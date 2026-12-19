#!/bin/sh
# Run from a checkout. The default tests require Python 3.10+ and C++17.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 checks/CheckPairs.py
python3 checks/Cycles.py
python3 checks/Patterns.py
"${CXX:-c++}" -std=c++17 -Wall -Wextra -pedantic -O3 checks/Enumerate.cpp -o "$tmp/enumerate"
"$tmp/enumerate" > "$tmp/observed"
cmp checks/Enumerate.log "$tmp/observed"
python3 checks/Crosscheck.py "$tmp/observed"
if [ "${1:-}" = "--lean" ]; then
    (cd lean && lean --version && lean Energy.lean > "$tmp/axioms")
    cmp lean/Energy.log "$tmp/axioms"
    cat "$tmp/axioms"
fi
