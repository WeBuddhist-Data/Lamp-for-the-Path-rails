use strict; use warnings; use utf8; binmode STDOUT,':utf8';
require './lib.pl'; our (@C,@U,@R);
sub sy { [ grep {length} split /[\x{f0b}\x{f0c}\x{f0d}-\x{f14}\x{f04}\x{f05}\x{f08}\s]+/, shift ] }
my @S=map { sy($_) } @C;
for my $u (@U) {
  my %hit;
  for my $k (0..$#{$u->{l}}) { my $w=sy($u->{l}[$k]); next unless @$w;
    my %g; for my $i (0..$#$w-2) { $g{"@$w[$i..$i+2]"}=$i }
    for my $ln (0..$#S) { my $s=$S[$ln]; next if @$s<3; my $best=0;
      for my $j (0..$#$s-2) { my $i=$g{"@$s[$j..$j+2]"}; next unless defined $i; my $n=3; $n++ while $i+$n<@$w && $j+$n<@$s && $w->[$i+$n] eq $s->[$j+$n]; $best=$n if $n>$best }
      $hit{$ln+1}{$k+1}=$best if $best>=($ENV{MIN}||4) } }
  print "$u->{id}: ", join(' ', map { my $l=$_; "$l(".join(',',map {"$_:$hit{$l}{$_}"} sort {$a<=>$b} keys %{$hit{$l}}).")" } sort {$a<=>$b} keys %hit), "\n";
}
