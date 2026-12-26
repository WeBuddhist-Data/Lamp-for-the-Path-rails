use strict; use warnings; use utf8;
our (@C,@U,@R);
sub rd { open my $h,'<:utf8',$_[0] or die; my @l=<$h>; s/[\r\n]+\z// for @l; @l }
@C=rd('comm-snapshot.md');
my @cur; my $f=0;
for (rd('root-snapshot.md')) { if (/^---\s*$/) { $f++; next } next if $f<2; next if /^#/ || !/\S/; my $x=$_;
  if ($x=~s/\s*\^(\d+-\d+)\s*$//) { push @cur,$x; push @U,{id=>$1,l=>[@cur]}; @cur=() } else { push @cur,$x } }
for my $u (@U) { push @R, map {{id=>$u->{id},k=>$_,t=>$u->{l}[$_]}} 0..$#{$u->{l}} }
sub syl { my $s=shift; [ grep { length } split /[\x{f0b}\x{f0c}\x{f0d}-\x{f14}\x{f04}\x{f05}\x{f08}\s]+/, $s ] }
sub sim { my ($a,$b)=@_; my ($n,$m)=(scalar @$a,scalar @$b); return 0 unless $n && $m; return 0 if $m>2*$n+2 || $n>2*$m+2;
  my @p=(0)x($m+1); for my $i (1..$n) { my @q=(0); for my $j (1..$m) { $q[$j]= $a->[$i-1] eq $b->[$j-1] ? $p[$j-1]+1 : ($p[$j]>$q[$j-1]?$p[$j]:$q[$j-1]) } @p=@q } 2*$p[$m]/($n+$m) }
1;
