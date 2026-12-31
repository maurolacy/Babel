#!/bin/bash
#
# Regression tests for BabelSearch.
#
# Usage: tests/run_tests.sh
# Can be run from anywhere; the suite cd's to the repository root.
# Requires the pi binary: build it first with `make`.

set -u

cd "$(dirname "$0")/.." || exit 1

if [ ! -x ./pi ]; then
    echo "error: ./pi not found; run 'make' first" >&2
    exit 1
fi

PASS=0
FAIL=0

check() {
    local name="$1" expected="$2" actual="$3"
    if [ "$expected" = "$actual" ]; then
        PASS=$((PASS + 1))
        echo "ok   - $name"
    else
        FAIL=$((FAIL + 1))
        echo "FAIL - $name"
        echo "       expected: [$expected]"
        echo "       actual  : [$actual]"
    fi
}

# Runs a full search and replays the emitted command, returning the
# last n characters of the decoded digit stream (where the phrase lands).
# ./pi terminates its output with a newline, hence the tr -d '\n'.
roundtrip() {
    local phrase="$1" n="$2"
    local out cmd
    out="$(./BabelSearch.sh "$phrase" 2>/dev/null)" || return 1
    cmd="$(printf '%s\n' "$out" | sed -n 's/^Command: //p')"
    [ -n "$cmd" ] || return 1
    eval "$cmd" | tr -d '\n' | tail -c "$n"
}

echo "== pi utility: known digits of Pi =="

check "pi base 10 (20 digits)" "31415926535897932384" "$(./pi 20 10)"
check "pi base 16 (12 digits)" "3243F6A8885A"         "$(./pi 12 16)"
check "pi base 2 (12 digits)"  "110010010001"         "$(./pi 12 2)"
check "pi base 36 (12 digits)" "353I5AB8P5FS"         "$(./pi 12 36)"
check "pi base 62 (12 digits)" "38mHUcirZ3g3"         "$(./pi 12 62)"

rc=0
./pi 10 1 >/dev/null 2>&1 || rc=$?
check "pi rejects invalid base (base range is 2-62)" "1" "$rc"

echo "== Babel.pl: regex generation =="

check "single char regex" \
    's/.*?(.).*/$1/' "$(./Babel.pl x)"
check "simple regex" \
    's/.*?(.)(?!\1)(.)(?!\1|\2)(.).*/$1$2$3/' "$(./Babel.pl abc)"
check "leading doubled char (used to emit an invalid (?!) lookahead)" \
    's/.*?(.)(.).*/$1$2/' "$(./Babel.pl aa)"
check "repeated char keeps distinct-digit constraints" \
    's/.*?(.)(?!\1)(.)(?!\1)(.).*/$1$2$3/' "$(./Babel.pl baa)"
check "no warnings on single char" "" \
    "$(./Babel.pl x 2>&1 >/dev/null)"

echo "== Babel.pl: key extraction =="
# The regex finds the leftmost digit window sharing the phrase's
# inequality pattern; the tr table then decodes it into the phrase.

check "extract window for abc" "yab" \
    "$(echo zzyyabcxx | perl -pe "$(./Babel.pl abc)")"
check "extract window for aa (leading doubled char)" "xa" \
    "$(echo xaay | perl -pe "$(./Babel.pl aa)")"
check "extract window for baa" "xbb" \
    "$(echo xbbyzc | perl -pe "$(./Babel.pl baa)")"
check "extract window for single char" "z" \
    "$(echo zxy | perl -pe "$(./Babel.pl x)")"

echo "== tr.py: translation tables =="

check "default identity table" \
    'iHuorMa\ 89ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz' \
    "$(./tr.py 10756243 'Hi Mauro')"
check "swapped digits" \
    'ba23456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz' \
    "$(./tr.py 10 ab)"
check "escapes space and backslash" \
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ\\ycdefghijklmnopqrstuvwxyz' \
    "$(./tr.py ab '\y')"
check "no SyntaxWarning (invalid escape)" "" \
    "$(python3 -W error::SyntaxWarning tr.py 10 ab 2>&1 >/dev/null)"

echo "== end-to-end: documented examples =="

# README Ex.1: "Hello, world!" at digit 274656, base 10
check "README Ex.1 round-trip" "Hello, world!" \
    "$(./pi 274656 10 | tr -d '\n' | tr '0-9' 'odr!,w elH' | tail -c 13)"

# "Hi Mauro": digit 379, base 8
check "Hi Mauro round-trip" "Hi Mauro" \
    "$(./pi 379 8 | tr -d '\n' | tr '0-7' 'iHuorMa ' | tail -c 8)"

echo "== end-to-end: full searches =="

check "search 'Hi'" "Hi" "$(roundtrip 'Hi' 2)"
check "search 'aa' (doubled first char)" "aa" "$(roundtrip 'aa' 2)"
check "search 'Hello, world!'" "Hello, world!" "$(roundtrip 'Hello, world!' 13)"
check "search 'Hi Mauro'" "Hi Mauro" "$(roundtrip 'Hi Mauro' 8)"

echo "== examples =="

# The example scripts are deterministic: a fixed digit offset and base,
# so their decoded streams must always end with the expected phrase.
check_example() {
    local script="$1" phrase="$2"
    local actual
    actual="$("$script" 2>/dev/null | tr -d '\n' | tail -c "${#phrase}")"
    check "example $(basename "$script")" "$phrase" "$actual"
}

check_example examples/Hello.sh "Hello, world!"
check_example examples/Tobe.sh "To be, or not to be: that is the question."
check_example examples/OhTiempo.sh "Oh tiempo tus piramides."
check_example examples/Alltheworld.sh "All the world's a stage,"

# Same as roundtrip, but with -b (BEST mode).
roundtrip_best() {
    local phrase="$1" n="$2"
    local out cmd
    out="$(./BabelSearch.sh -b "$phrase" 2>/dev/null)" || return 1
    cmd="$(printf '%s\n' "$out" | sed -n 's/^Command: //p')"
    [ -n "$cmd" ] || return 1
    eval "$cmd" | tr -d '\n' | tail -c "$n"
}

echo "== BEST mode (-b|--best) =="

# -b keeps scanning after the first hit (descending) and reports the
# encoding that occurs earliest in Pi, measured in bits across bases.
# For these short phrases the earliest encoding is in the smallest base.
check "BEST search 'Hi' (-b)" "Hi" "$(roundtrip_best 'Hi' 2)"
check "BEST search 'aa' (-b)" "aa" "$(roundtrip_best 'aa' 2)"
check "-b flag and BEST=1 env agree" \
    "$(./BabelSearch.sh -b 'Hi' 2>/dev/null)" \
    "$(BEST=1 ./BabelSearch.sh 'Hi' 2>/dev/null)"

echo "== options =="

# -d/--digits and -m/--max must not change the reported hit when the
# default horizon already covers it.
check "-d/-m options preserve the result" \
    "$(./BabelSearch.sh -d 200000 -m 50 'Hi Mauro' 2>/dev/null | grep -E '^(Digits|Base|Key)')" \
    "$(./BabelSearch.sh 'Hi Mauro' 2>/dev/null | grep -E '^(Digits|Base|Key)')"
check "unknown option exits nonzero with usage" "1" \
    "$(./BabelSearch.sh --nope hi >/dev/null 2>&1; echo $?)"

echo "== strict mode (-s|--strict) =="

# -s searches only the base matching the number of unique symbols in the
# phrase: no representation redundancy.
check "strict 'Hi Mauro' scans only base 8" "8" \
    "$(./BabelSearch.sh -s 'Hi Mauro' 2>/dev/null | sed -n 's/^Base   : //p')"
check "strict + best in the minimal base" "379" \
    "$(./BabelSearch.sh -s -b 'Hi Mauro' 2>/dev/null | sed -n 's/^Digits : //p')"
check "strict refuses redundancy (cebolla not in base 14)" \
    "Phrase not found within 1563867 digits in any base from 14 to 14" \
    "$(./BabelSearch.sh -s 'como me gusta la cebolla cruda' 2>&1 >/dev/null)"

echo "== failure handling =="

out="$(MAX=3 DIGITS=100 ./BabelSearch.sh 'a phrase too long to be found' 2>&1 >/dev/null)"
check "not-found reports an error" \
    "Phrase not found within 100 digits in any base from 16 to 3" "$out"

run_rc=0
MAX=3 DIGITS=100 ./BabelSearch.sh 'a phrase too long to be found' >/dev/null 2>&1 || run_rc=$?
check "not-found exits nonzero" "1" "$run_rc"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
