use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $s,'<:utf8','segs.txt' or die; my @S; while(<$s>){ chomp; my($i,$L,$x)=split / /,$_,3; $S[$i]=[$L,$x] }
my $w=$ENV{W}||70;
for (@ARGV) { my($a,$b)=/(\d+)-(\d+)/; my $last='';
  for my $i ($a..$b) { my($L,$x)=@{$S[$i]}; if($L ne $last){print "\n== $L: ";$last=$L} $x=substr($x,0,$w).'…'.substr($x,-$w) if length($x)>2*$w+10; print "[$i] $x " } print "\n" }
