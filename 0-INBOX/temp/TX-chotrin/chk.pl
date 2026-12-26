use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub rd { open my $h,'<:utf8',$_[0] or die; my @l=<$h>; s/[\r\n]+\z// for @l; @l }
my @segL; for (rd('../TOC-chotrin/segs.txt')) { my($i,$L)=split / /; $segL[$i]=substr($L,1) }
my @N=map { my($n,$s,$t)=split /\|/; [$n,$segL[$s],$t] } rd('../TOC-chotrin/tree.txt');
my @L=rd('../../ལམ་སྒྲོན་འགྲེལ་པ་མཆོད་སྤྲིན།/ལམ་སྒྲོན་འགྲེལ་པ་མཆོད་སྤྲིན།-transcluded.md');
# map each embed to the source line it precedes
my @C=rd('comm-snapshot.md'); my $c=0; my @g; my $prev='';
for my $i (0..$#L) { my $l=$L[$i];
  if ($l=~/^!\[\[.*#\^([\w-]+)\]\]/) { push @g,$1; next }
  next unless $l=~/\S/;
  (my $k=$l)=~s/\s+//g;
  my $j=$c; $j++ while $j<@C && do { (my $x=$C[$j])=~s/\s+//g; index($x,$k)<0 };
  die "lost $i" if $j>=@C;
  if (@g) { my @in=grep { $_->[1]<=$j+1 } @N; my $node=$in[-1];
    print "L",$j+1," [@g] | ",($node?"$node->[0] $node->[2]":'-')," | ...",substr($prev,-55),"  >>  ",substr($l,0,30),"\n"; @g=() }
  $prev=$l; $c=$j }
