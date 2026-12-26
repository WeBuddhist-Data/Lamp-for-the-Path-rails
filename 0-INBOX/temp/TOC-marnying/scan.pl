use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','snapshot.md' or die; my @S; my $ln=0;
while(<$h>){ $ln++; s/\s+\z//; next unless /\S/; next if $ln<($ENV{FIRST}||1); push @S,map {[$ln,$_]} grep {/\S/} split /(?<=[།༑༔])[\s།]*|(?<=[ཀགཤ]) +/, $_ }
open my $s,'>:utf8','segs.txt' or die; print $s "$_ L$S[$_][0] $S[$_][1]\n" for 0..$#S;
my $num='(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[ཀ-ྼ]+)?|ཉི་ཤུ[ཀ-ྼ་]*|སུམ་ཅུ[ཀ-ྼ་]*)';
my $ord='(?:དང་པོ|(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[ཀ-ྼ]+?)??|ཉི་ཤུ[ཀ-ྼ་]*?)་?པ)';
my @hit;
for my $i (0..$#S) { my $x=$S[$i][1];
  my $o = $x=~/(?:^|[ནོ]་|^ན་|ཀྱི་ས་)$ord(?:་|།|$)/;
  my $e = $x=~/(?:ལ|ལས|དེ་ལ|ནི)་?(?:ཡང་)?$num(?:་པོ)?(?:་ལས|་ཡིན|་ཡོད|་སྟེ|་ཏེ)?[།༑]/ || $x=~/$num(?:་པོ)?་?(?:ལས|སྟེ|ཏེ)།?\s*$/;
  push @hit,[$i,($o?'O':'').($e?'E':'')] if $o||$e }
open my $w,'>:utf8','hits.txt' or die; for (@hit) { my($i,$t)=@$_; print $w "$i L$S[$i][0] $t $S[$i][1]\n" }
print "segments ",scalar(@S),", hits ",scalar(@hit),", enum ",scalar(grep {$_->[1]=~/E/} @hit),"\n";
