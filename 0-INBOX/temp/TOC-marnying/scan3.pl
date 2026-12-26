use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $s,'<:utf8','segs.txt' or die; my @S; while(<$s>){ chomp; my($i,$L,$x)=split / /,$_,3; $S[$i]=[$L,$x] }
my $n='(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[ཀ-ྼ]+?)??|ཉི་ཤུ[ཀ-ྼ་]*?)';
# division statements: "... X-ལས / -སྟེ / ལ N / དང་N"
my %h;
for my $i (0..$#S) { my $x=$S[$i][1];
  $h{$i}='E' if $x=~/(?:^|་)$n(?:་པོ)?་?(?:ལས|སྟེ|ཏེ|ཡོད|ཡིན)་?[།༑]?\s*$/
    or $x=~/(?:ལ་|ལ་ནི་|ལ་ཡང་|དེ་ལ་)$n(?:་པོ)?[་།༑]?\s*$/
    or $x=~/དང་$n(?:་པོ)?(?:་ལས|་གྱི|་ཡོད|་ཡིན|་སྟེ|་ཏེ|་ལ)?[་།༑]?\s*$/
    or $x=~/གཉིས་ཀྱི[་།༑]?\s*$/ or $x=~/$n་གྱི[།༑]?\s*$/;
}
for my $i (sort {$a<=>$b} keys %h) { my $x=$S[$i][1]; $x=substr($x,0,30)."…".substr($x,-110) if length($x)>145; print "$i $S[$i][0] $x\n" }
