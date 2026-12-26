use strict; use warnings; use utf8; binmode STDOUT,':utf8';
do './lib.pl' or die $@||$!; our (@C,@U,@R);
my @rs=map {syl($_->{t})} @R;
open my $o,'>:utf8','quotes.txt' or die; my %seen; my $i=0;
while ($i<@C) { if ($C[$i]!~/\S/) {$i++;next} my $s=$i; $i++ while $i<@C && $C[$i]=~/\S/; my $e=$i-1;
  my @hits; my $any=0;
  for my $ln ($s..$e) { next if length($C[$ln])>200; my $a=syl($C[$ln]); my @best=(0,-1); for my $r (0..$#R) { my $x=sim($a,$rs[$r]); @best=($x,$r) if $x>$best[0] }
    if ($best[0]>=0.6) { $any=1; my $r=$R[$best[1]]; push @hits,sprintf("%d:%s.%d(%.2f)",$ln+1,$r->{id},$r->{k}+1,$best[0]); push @{$seen{$best[1]}},$ln+1 } else { push @hits,($ln+1).":-" } }
  print $o "L",$s+1,"-",$e+1," @hits\n" if $any }
print "root lines ",scalar(@R),"; not quoted as a verse line: ",scalar(grep {!$seen{$_}} 0..$#R),"\n";
print join(' ',map {"$R[$_]{id}.".($R[$_]{k}+1)} grep {!$seen{$_}} 0..$#R),"\n";
