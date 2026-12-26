use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $s,'<:utf8','segs.txt' or die; my @S=<$s>; chomp @S;
open my $h,'<:utf8','hits.txt' or die; my %seen; while(<$h>){ /^(\d+)/ and $seen{$1}=1 }
my $n='(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[ཀ-ྼ]+)?)';
for my $i (0..$#S) { next if $seen{$i}; my ($k,$L,$x)=split / /,$S[$i],3; next if length($x)>90;
  print "$i $L $x\n" if $x=~/(?:^|་)$n(?:་པོ)?་?(?:ལས|སྟེ|ཡོད|ཡིན|ཏེ)?[།༑]?\s*$/ && $x=~/(?:ལ་|ལས་|ནི་|དོན་|པས་|ལྟར་ན་)/
    or $x=~/^(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ)(?:་|།)/ or $x=~/(?:འོ|གོ|ངོ|དོ|ནོ|བོ|མོ|རོ|ལོ|སོ)།$/ && $x=~/དང་།/ }
