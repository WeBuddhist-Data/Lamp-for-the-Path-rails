use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','comm-snapshot.md' or die; my @C=<$h>; s/\s+\z// for @C;
for my $r (@ARGV) { my($a,$b,$w)=split /[-:]/,$r; $w//=100; for my $i ($a..$b) { my $l=$C[$i-1]; next unless $l=~/\S/; print "$i: ",(length($l)>2*$w ? substr($l,0,$w)." …[".length($l)."]… ".substr($l,-$w) : $l),"\n" } print "--\n" }
