# BabelSearch

Search for arbitrary strings or phrases in the digits of Pi.
Inspired by Jorge Luis Borges's [[1]] short story, "_La Biblioteca de Babel_". [[2]]

[1]: https://en.wikipedia.org/wiki/Jorge_Luis_Borges
[2]: https://en.wikipedia.org/wiki/The_Library_of_Babel

## Dependencies

    libgmp >= 5.0.2

## Installation / Usage

    $ make # compiles pi utility
    $ make install # installs pi utility to /usr/local/bin (optional)
    $ ./BabelSearch.sh <phrase> # Search for 'phrase' in the digits of Pi
    $ pi <digits> <base> | tr <table> # Uses BabelSearch.sh reported values to generate output

`BabelSearch.sh` can be invoked from any directory, and takes options
(the like-named environment variables still work as defaults):

    $ ./BabelSearch.sh <phrase>                 # scan bases ascending, stop at the first hit
    $ ./BabelSearch.sh -d 10000000 <phrase>     # search more digits of Pi
    $ ./BabelSearch.sh -m 36 <phrase>           # limit the highest base tried
    $ ./BabelSearch.sh -b <phrase>              # scan all bases, in descending order, and
                                                # report the encoding occurring earliest in
                                                # Pi, measured in bits across bases
    $ ./BabelSearch.sh -s <phrase>              # search only the base matching the phrase's
                                                # number of unique symbols (overrides --max;
                                                # digit horizon scaled to match bit coverage)

## Examples
### Ex. 1

Search for "Hello, world!" in the digits of Pi

    $ ./BabelSearch.sh Hello, world!
    Hello, world!
    10
    Perlre : s/.*?(.)(?!\1)(.)(?!\1|\2)(.)(?!\1|\2)(.)(?!\1|\2|\3|\4)(.)(?!\1|\2|\3|\4|\5)(.)(?!\1|\2|\3|\4|\5|\6)(.)(?!\1|\2|\3|\4|\5|\6|\7)(.)(?!\1|\2|\3|\4|\6|\7|\8)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9)(.)(?!\1|\2|\5|\6|\7|\8|\9|\10)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9|\10|\11)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9|\10|\11|\12)(.).*/$1$2$3$4$5$6$7$8$9$10$11$12$13/
    Digits : 274656
    Base   : 10
    Key    : 9788046502813
    Command: ./pi 274656 10 | tr 0-9 odr\!,w\ elH
    $ pi 274656 10 | tr 0-9 odr\!,w\ elH
    ...
    ...
    ...
    r,re,!!,H,!eHor!lr,H,H,,welwd ,H! dreo!r ,r!!HoH,w,,lol roorl!w!wr r dewrHldl!wwrwrHello, world!
    $ 

### Ex. 2
Search for a random phrase like 'scallop shells are cool'

    $ ./BabelSearch.sh scallop shells are cool
    scallop shells are cool
    10
    11
    12
    13
    14
    15
    16
    17
    18
    19
    20
    21
    Perlre : s/.*?(.)(?!\1)(.)(?!\1|\2)(.)(?!\1|\2|\3)(.)(?!\1|\2|\3)(.)(?!\1|\2|\3|\4|\5)(.)(?!\1|\2|\3|\4|\5|\6)(.)(?!\1|\2|\3|\4|\5|\6|\7)(.)(?!\2|\3|\4|\5|\6|\7|\8)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9|\10)(.)(?!\1|\2|\3|\6|\7|\8|\9|\10|\11)(.)(?!\1|\2|\3|\6|\7|\8|\9|\10|\11)(.)(?!\2|\3|\4|\5|\6|\7|\8|\10|\11|\12|\13)(.)(?!\1|\2|\3|\4|\5|\6|\7|\9|\10|\11|\12|\13|\14)(.)(?!\1|\2|\4|\5|\6|\7|\8|\9|\10|\11|\12|\13|\14|\15)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9|\10|\11|\12|\13|\14|\15|\16)(.)(?!\1|\2|\3|\4|\5|\6|\7|\8|\9|\10|\12|\13|\14|\15|\16|\17)(.)(?!\1|\2|\3|\4|\5|\6|\7|\9|\10|\11|\12|\13|\14|\16|\17|\18)(.)(?!\1|\3|\4|\5|\6|\7|\8|\9|\10|\11|\12|\13|\14|\15|\16|\17|\18|\19)(.)(?!\1|\2|\3|\4|\5|\7|\8|\9|\10|\11|\12|\13|\14|\15|\16|\17|\18|\19|\20)(.)(?!\1|\2|\3|\4|\5|\7|\8|\9|\10|\11|\12|\13|\14|\15|\16|\17|\18|\19|\20)(.)(?!\1|\2|\3|\6|\7|\8|\9|\10|\11|\14|\15|\16|\17|\18|\19|\20|\21|\22)(.).*/$1$2$3$4$5$6$7$8$9$10$11$12$13$14$15$16$17$18$19$20$21$22$23/
    Digits : 600070
    Base   : 21
    Key    : KCHAF4I2G3BFD9256EJ1048
    Command: ./pi 600070 21 | tr 0-9A-K oc\ hoar7lsleclelsap\ s
    $ pi 600070 21 | tr 0-9A-K oc\ hoar7lsleclelsap\ s
    ...
    ...
    ...
    csocle lshpe7 c7po els7  lcpelccoc7lhsleerpsl sscallop shells are cool
    $ 

### Ex. 3
Michael's full name is first encoded starting at the digit 483967, in base 26

    $ pi 483989 26 | tr 0-9A-P 0norpl6hsei\ hbloaeKJmc\ MuP
    ...
    ...
    ...
    0ocrimK6bhieorcJnis chhKiPhplmlPmKebbr oespb eMichael Joseph Kornblum
    $ 

### Ex. 4
Share a secret
    
    $ pi 184145 32 | tr 0-9A-V ua\ \ aodlmc\ rblelGm\ teLoNcoQgsTau
    ...
    ...
    ...

### Ex. 5
Best mode: the same secret as Ex. 4, found much earlier in Pi

    $ ./BabelSearch.sh -b 'como me gusta la cebolla cruda'
    como me gusta la cebolla cruda
    62
    61 (horizon 666)
    60 (horizon 669)
    59 (horizon 672)
    58 (horizon 228)
    ...
    14 (horizon 351)
    Digits : 227
    Base   : 59
    Key    : hHXlTDwsBqtWov1cOKSr8guiTC697N
    Command: ./pi 227 59 | tr 0-9A-Za-w 0l2345rdouAgcmEFGoIJcLMa\ PQRe\ UVtmYZabadeflcajkomnapub\ sl\ e
    $ ./pi 227 59 | tr 0-9A-Za-w 0l2345rdouAgcmEFGoIJcLMa\ PQRe\ UVtmYZabadeflcajkomnapub\ sl\ e
    ...
    ...
    ...
    paIccomo me gusta la cebolla cruda
    $ 

Ex. 4 found this phrase by hand in base 32, at digit 184,145 -- and that is
exactly what the default scan reports: it tries bases in ascending order and
stops at the first hit. With `-b|--best`, the scan continues through every
base, in descending order, and reports the encoding that occurs earliest in
Pi. Since digit counts are not comparable across bases (a digit in base b is
worth log2(b) bits), "earliest" is measured in bits: the Ex. 4 hit sits some
920,725 bits into Pi, while the base 59 one found here sits only ~1,337 bits
in -- almost 700 times earlier. The `(horizon N)` lines show the search depth
computed for each remaining base from the best hit found so far: only windows
ending before that can possibly do better.

### Ex. 6
Strict mode: no redundancy

    $ ./BabelSearch.sh -s Borges
    Borges
    6
    Perlre : s/.*?(.)(?!\1)(.)(?!\1|\2)(.)(?!\1|\2|\3)(.)(?!\1|\2|\3|\4)(.)(?!\1|\2|\3|\4|\5)(.).*/$1$2$3$4$5$6/
    Digits : 21
    Base   : 6
    Key    : 410523
    Command: ./pi 21 6 | tr 0-5 roesBg
    $ ./pi 21 6 | tr 0-5 roesBg
    ...
    ...
    ...
    srgrssrrgoBogoeBorges
    $ 

`-s|--strict` searches only the base equal to the number of unique symbols in
the phrase: the information-theoretic minimum, with no representation
redundancy. It overrides `--max`, composes with `-b`, and -- to be fair to
the sparser digits -- its digit horizon is scaled up by log2(max)/log2(min),
so it covers the same number of bits a full scan of the densest base would.

The trade-off is brutal, and quantifiable. In the strict base, every valid
window must map the k unique symbols of the phrase injectively onto the k
available digits -- a bijection -- so there are exactly k! valid encodings,
and the expected first occurrence of any of them sits at depth k^L/k!, L
being the phrase length. For "Borges" (k=6, L=6) that is 6^6/6! = 65 digits,
and it is indeed found at digit 21. But every repeated character in the
phrase multiplies that wait by k: the Ex. 4 phrase (k=14, L=30) works out to
14^30/14! ~ 2.8e+23 digits. Not found in the first 1.5 million (the scaled
horizon), nor in the first ten million, nor plausibly ever. Strict mode
works for words; it fails for sentences, and the failure is a theorem.

(Pedantic footnote: even strict mode keeps a k!-fold freedom -- which
bijection gets used is decided after the match. Fixing a canonical
digit-to-letter alphabet in advance would remove even that, pushing the
depth to k^L. The Library of Babel contains every possible book; strict
mode just agrees to search a single shelf.)

## Testing

    $ tests/run_tests.sh # runs the regression suite (run `make` first)

The suite checks the pi utility against known digits of Pi in several bases,
the generated regexes and translation tables, and round-trips a few full
searches, including the examples above.

## Applications

As far as I know, there are none! And that's one of the things I particularly like about it. Perhaps a nice T-shirt can
be built based on the output results.

In any case, it's a fun little program to play around with. Feel free to create an issue if you have any questions or
comments.