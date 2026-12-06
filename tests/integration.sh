#!/bin/sh
# Integration test: run the built program and check its output.
# Usage: tests/integration.sh ./app [wrapper...]
# Anything after the program (for example a valgrind command) runs it.
set -eu

APP=$1
shift
WRAPPER="$*" # empty, or e.g. "valgrind --error-exitcode=1 -q"

failures=0
check() {
    desc=$1
    input=$2
    expected=$3
    actual=$(printf '%s' "$input" | $WRAPPER "$APP")
    if [ "$actual" = "$expected" ]; then
        echo "ok:   $desc"
    else
        echo "FAIL: $desc: expected '$expected', got '$actual'"
        failures=$((failures + 1))
    fi
}

check "empty input" "" "0"
check "one line" "hello world" "2"
check "several lines" "a b
c

d e f" "6"

if [ "$failures" -ne 0 ]; then
    echo "$failures integration test(s) failed."
    exit 1
fi
echo "All integration tests passed."
