#!/bin/bash

# Search for an arbitrary phrase in the digits of Pi.
# Emits the base, digit offset, key and a ready-to-run command that
# reproduces the phrase from the digits of Pi.
#
# Usage:
#   BabelSearch.sh [-b|--best] [-d|--digits <n>] [-m|--max <n>] <phrase>
#
# Options (like-named environment variables kept as fallbacks):
#   DIGITS  number of digits of Pi to search (default 1000000)
#   MAX     maximum numerical base to try    (default 62)
#   BEST    when set (or -b|--best given), after the first hit keep scanning
#           the remaining bases and report the encoding that occurs
#           earliest in Pi. Digit counts are not comparable across bases
#           (a digit in base b is worth log2(b) bits), so "earliest" is
#           measured in bits: a hit ending at digit d in base b sits
#           d*log2(b) bits into Pi. Bit equivalence turns the current best
#           into a per-base digit horizon, best_bits/log2(n): only windows
#           ending before it can win. Bases above the first hit are always
#           checked, since a first appearance can very well happen at a
#           bigger base, out of chance. Bases below it were already scanned
#           up to DIGITS with no hit, so they need extending only when
#           their horizon exceeds DIGITS (a window straddling the old end
#           of the stream and completing in the extension is found by the
#           full re-scan).

# Run from the directory containing this script, so that ./Babel.pl,
# ./pi.sh, ./pi and ./tr.py resolve correctly.
cd "$(dirname "$0")" || exit 1

# Options (like-named environment variables kept as fallbacks)
DIGITS="${DIGITS:-1000000}"
MAX="${MAX:-62}"
BEST="${BEST:-0}"

usage() {
    echo "Usage: $0 [-b|--best] [-d|--digits <n>] [-m|--max <n>] <phrase>" >&2
    echo "  -b, --best          scan all bases and report the encoding occurring" >&2
    echo "                      earliest in Pi, measured in bits across bases" >&2
    echo "  -d, --digits <n>    number of digits of Pi to search (default 1000000)" >&2
    echo "  -m, --max <n>       maximum numerical base to try (default 62)" >&2
}

numeric() { # numeric <value>: true if a positive integer
    case "$1" in ''|*[!0-9]*) return 1 ;; *) return 0 ;; esac
}

while [ $# -gt 0 ]
do
    case "$1" in
        -b|--best) BEST=1 ;;
        -d|--digits) [ $# -ge 2 ] || { usage; exit 1; }; shift; DIGITS="$1" ;;
        --digits=*) DIGITS="${1#*=}" ;;
        -m|--max) [ $# -ge 2 ] || { usage; exit 1; }; shift; MAX="$1" ;;
        --max=*) MAX="${1#*=}" ;;
        --) shift; break ;;
        -*) usage; exit 1 ;;
        *) break ;;
    esac
    shift
done

PHRASE="$*"
[ -z "$PHRASE" ] && { usage; exit 1; }

numeric "$DIGITS" || { echo "error: --digits expects a positive integer" >&2; exit 1; }
numeric "$MAX" || { echo "error: --max expects a positive integer" >&2; exit 1; }
[ "$MAX" -gt 62 ] && { echo "error: --max cannot exceed 62 (the pi utility's limit)" >&2; exit 1; }
[ "$MAX" -lt 2 ] && { echo "error: --max cannot be smaller than 2" >&2; exit 1; }

# Min numerical base to search: the number of distinct characters in the
# phrase, clamped to the minimum base supported by ./pi (2)
MIN=`echo -n "$PHRASE" | sed 's/\(.\)/\1\n/g' | sort -u | wc -l | tr -d ' '`
[ "$MIN" -lt 2 ] && MIN=2

# Phrase length: every matching window spans exactly this many digits
LEN=`echo -n "$PHRASE" | wc -c | tr -d ' '`

echo "$PHRASE"
REGEX=`./Babel.pl "$PHRASE"`
# Search regex without the leading lazy .*? (which swallows the prefix and
# hides the match position), with a marker appended to the replacement:
# a single Pi computation then yields hit detection (marker present), the
# end digit (length of the output up to the marker) and the key (its last
# LEN characters) in one shot.
REGEX2=`echo "$REGEX" | sed 's/\.\*?//'`
REGEX2_MARK="${REGEX2%/}"'\x01/'

# search_base <base> <horizon>
# Emits "<end-digit> <key>" when a window ends within <horizon> digits;
# returns 1 (and prints nothing) otherwise.
search_base() {
    local B="$1" H="$2" OUT KOUT D
    OUT=`./pi.sh "$B" "$REGEX2_MARK" "$H"`
    case "$OUT" in *$'\x01'*) ;; *) return 1 ;; esac
    KOUT="${OUT%%$'\x01'*}"
    D=${#KOUT}
    echo "$D ${KOUT:$((D-LEN)):LEN}"
}

# bits_of <end-digit> <base>: bit position of a window ending at <end-digit>
bits_of() {
    awk -v d="$1" -v b="$2" 'BEGIN { print d*log(b)/log(2) }'
}

# horizon_for <bits> <base>: last digit whose window could still beat <bits>
horizon_for() {
    awk -v bits="$1" -v b="$2" 'BEGIN { printf "%d", int(bits*log(2)/log(b)) + 1 }'
}

better() { # better <bits-a> <bits-b>: true if a < b
    awk -v a="$1" -v b="$2" 'BEGIN { exit !(a < b) }'
}

BEST_BASE=""
BEST_D=""
BEST_KEY=""
BEST_BITS=""

record() { # record <base> <end-digit> <key>
    BEST_BASE="$1"
    BEST_D="$2"
    BEST_KEY="$3"
    BEST_BITS=`bits_of "$2" "$1"`
}

# Phase 1: ascending scan for the first hit, full horizon
for B in `seq "$MIN" "$MAX"`
do
    echo "$B"
    RES=`search_base "$B" "$DIGITS"` && { record "$B" $RES; break; }
done

if [ -n "$BEST_BASE" ] && [ "$BEST" = "1" ]; then
    # Phase 2: bigger bases. Only windows ending before best_bits/log2(B)
    # can beat the current best, and chance alone makes them worth checking.
    for B in `seq $((BEST_BASE + 1)) "$MAX"`
    do
        H=`horizon_for "$BEST_BITS" "$B"`
        [ "$H" -lt "$LEN" ] && continue
        echo "$B (horizon $H)"
        RES=`search_base "$B" "$H"` || continue
        set -- $RES
        BITS=`bits_of "$1" "$B"`
        if better "$BITS" "$BEST_BITS"
        then
            record "$B" "$1" "$2"
        fi
    done

    # Phase 3: smaller bases were already scanned to DIGITS with no hit,
    # so they need extending only when their horizon goes past DIGITS.
    for B in `seq "$MIN" $((BEST_BASE - 1))`
    do
        H=`horizon_for "$BEST_BITS" "$B"`
        [ "$H" -le "$DIGITS" ] && continue
        [ "$H" -lt "$LEN" ] && continue
        echo "$B (horizon $H)"
        RES=`search_base "$B" "$H"` || continue
        set -- $RES
        BITS=`bits_of "$1" "$B"`
        if better "$BITS" "$BEST_BITS"
        then
            record "$B" "$1" "$2"
        fi
    done
fi

if [ -z "$BEST_BASE" ]; then
    echo "Phrase not found within $DIGITS digits in any base from $MIN to $MAX" >&2
    exit 1
fi

TR="`./tr.py "$BEST_KEY" "$PHRASE"`"
echo "Perlre : $REGEX"
echo "Digits : $BEST_D"
echo "Base   : $BEST_BASE"
echo "Key    : $BEST_KEY"
echo -n "Command: ./pi $BEST_D $BEST_BASE | tr "
if [ "$BEST_BASE" -gt 10 ]
then
    echo -n 0-9
    if [ "$BEST_BASE" -gt 36 ]
    then
        echo -n A-Z
        D=`expr 60 + "$BEST_BASE"`
        D=`echo "obase=16;$D" | bc`
        echo -n -e "a-\x$D"
    else
        D=`expr 54 + "$BEST_BASE"`
        D=`echo "obase=16;$D" | bc`
        echo -n -e "A-\x$D"
    fi
else
    D=`expr 47 + "$BEST_BASE"`
    D=`echo "obase=16;$D" | bc`
    echo -n -e "0-\x$D"
fi
echo -n " "
BACKS=`echo -n "$TR" | sed 's/[^\\]*//g' | wc -c | tr -d ' '`
echo "$TR" | sed "s/\(.\{$[BEST_BASE + $BACKS]\}\).*/\1/"
