use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $s,'<:utf8','segs.txt' or die; my @S; while(<$s>){ chomp; my($i,$L,$x)=split / /,$_,3; $S[$i]=[$L,$x] }
for (@ARGV) { my($a,$b)=/(\d+)-(\d+)/; my($L,$buf)=('','');
  for my $i ($a..$b) { my $x=$S[$i][1]; $x=substr($x,0,70).'…'.substr($x,-70) if length($x)>150; $buf.="[$i] $x " }
  print "== $S[$a][0]: $buf\n" }
