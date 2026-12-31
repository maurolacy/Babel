#!/usr/bin/perl -w

#use strict;

$P = $ARGV[0];

@P = split //, $P;

for ( $k=0; $k < @P ; $k++ ) {
	$P{$P[$k]} .= "$k";
}

$s = '';

print 's/.*?(.)';

for ( $k=1; $k < @P; $k++ ) {
    # exclude the digits already bound to *different* characters:
    # digits mapping to the same character are allowed to repeat
    $f=1;
    for ($h=0; $h < $k ; $h++ ) {
        $i=$h+1;
        if ( $P[$h] ne $P[$k]) {
            if ($f) {
                print '(?!';
                $f=0;
            } else {
                print '|';
            }
            print "\\$i";
        }
    }
    if (!$f) {
        print ')';
    }
    # else: every previous char equals the current one, so there is
    # nothing to exclude (an empty (?!) would never match)
    $s .= "\$$i";
    print '(.)';
}
$i++;
print ".*/$s\$$i/\n";
