use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $s,'<:utf8','segs.txt' or die;
my $ord='(?:དང་པོ|(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[ཀ-ྼ]+?)??)་?[པབ])';
while(<$s>){ chomp; my($i,$L,$x)=split / /,$_,3;
  # ordinal heading at start of a segment, or directly after a case particle inside it
  while($x=~/(?:^|[།༎] *|(?:ལས|ཀྱི|གྱི|གི)་)($ord(?:་[^།༎]{0,110})?[།༎]?)/g){ my $h=$1; next unless $h=~/^$ord(?:་|།)/;
    my $p=pos($x); print "$i $L ",length($h)>110?substr($h,0,110).'…':$h,"\n" } }
