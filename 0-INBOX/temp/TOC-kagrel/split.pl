use strict; use warnings; use utf8;
open my $h,'<:utf8','snapshot.md' or die; open my $o,'>:utf8','segs.txt' or die; my($L,$fm,$n)=(0,0,0);
while(<$h>){ $L++; s/[\r\n]+\z//; if (/^---\s*$/ && $fm<2) { $fm++; next } next if $fm<2; tr/\x{f0c}/\x{f0b}/;
  for my $p (/([^\x{f0d}-\x{f14}]*[\x{f0d}-\x{f14}]+(?:\s+[\x{f0d}-\x{f14}]+)*|[^\x{f0d}-\x{f14}]+$)/g) { (my $t=$p)=~s/^\s+|\s+$//g; next unless length $t; print $o ++$n," L$L $t\n" } }
print "segments $n, lines $L\n";
