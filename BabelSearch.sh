#!/bin/bash

# Search for an arbitrary phrase in the digits of Pi.
# Emits the base, digit offset, key and a ready-to-run command that
# reproduces the phrase from the digits of Pi.
#
# Environment overrides:
#   DIGITS  number of digits of Pi to search (default 1000000)
#   MAX     maximum numerical base to try    (default 62)

# Run from the directory containing this script, so that ./Babel.pl,
# ./pi.sh, ./pi and ./tr.py resolve correctly.
cd "$(dirname "$0")" || exit 1

PHRASE="$*"
[ -z "$PHRASE" ] && echo "Usage: $0 <phrase>" && exit 1

# Number of digits to search for
DIGITS="${DIGITS:-1000000}"
# Max numerical base to search
MAX="${MAX:-62}"

# Min numerical base to search: the number of distinct characters in the
# phrase, clamped to the minimum base supported by ./pi (2)
MIN=`echo -n "$PHRASE" | sed 's/\(.\)/\1\n/g' | sort -u | wc -l | tr -d ' '`
[ "$MIN" -lt 2 ] && MIN=2

echo "$PHRASE"
REGEX=`./Babel.pl "$PHRASE"`

KEY=""
LEN="$DIGITS"
for B in `seq "$MIN" "$MAX"`
do
    echo "$B"
    KEY=`./pi.sh "$B" "$REGEX" "$DIGITS"`
    LEN=`echo -n "$KEY" | wc -c | tr -d ' '`
    if [ "$LEN" -lt "$DIGITS" ]
    then
        break
    fi
done

if [ -n "$KEY" ] && [ "$LEN" -lt "$DIGITS" ]
then
    REGEX2=`echo "$REGEX" | sed 's/\.\*?//'`
    TR="`./tr.py "$KEY" "$PHRASE"`"
    D=`./pi "$DIGITS" "$B" | perl -pe "$REGEX2" | wc -c | tr -d ' '`
    D=`expr "$D" - 1` # gmp-chudnovsky
    echo "Perlre : $REGEX"
    echo "Digits : $D"
    echo "Base   : $B"
    echo "Key    : $KEY"
    echo -n "Command: ./pi $D $B | tr "
    if [ "$B" -gt 10 ]
    then
        echo -n 0-9
        if [ "$B" -gt 36 ]
        then
            echo -n A-Z
            D=`expr 60 + "$B"`
            D=`echo "obase=16;$D" | bc`
            echo -n -e "a-\x$D"
        else
            D=`expr 54 + "$B"`
            D=`echo "obase=16;$D" | bc`
            echo -n -e "A-\x$D"
        fi
    else
        D=`expr 47 + "$B"`
        D=`echo "obase=16;$D" | bc`
        echo -n -e "0-\x$D"
    fi
    echo -n " "
    BACKS=`echo -n "$TR" | sed 's/[^\\\\]*//g' | wc -c | tr -d ' '`
    echo "$TR" | sed "s/\(.\{$[B + $BACKS]\}\).*/\1/"
else
    echo "Phrase not found within $DIGITS digits in any base from $MIN to $MAX" >&2
    exit 1
fi
