use strict; use warnings; use utf8; binmode STDOUT,':utf8';
require './lib.pl'; our (@C,@U);
my $name='ལམ་སྒྲོན་དཀའ་འགྲེལ།'; my $root='1-SOURCES/Text/ལམ་སྒྲོན།.md'; my $copy="0-INBOX/$name/ལམ་སྒྲོན། དུམ་བུ། དཀའ་འགྲེལ།.md";
my %split=('1-8'=>[2,2]);
# [commentary line, lead string for a cut inside a line ('' = before the line), units]
my @G=(
[10,'','0-1'],[12,'','0-2'],[71,'','1-1'],[78,'དེ་ལ་ཆུང་དང་','1-2 1-3 1-4'],[81,'','1-5'],
[99,'དེ་ལྟ་བུའི་སེམས་ཅན་ཆེན་པོ་དེ་ལ','1-6'],[106,'','1-7'],[113,'','1-8a'],[215,'','1-8b'],
[225,'དང་པོར་སྐྱབས་འགྲོ་ལན་གསུམ','1-9'],[253,'དེ་ལྟར་སྐྱབས་སུ་འགྲོ་བ་ཁྱད་པར་ཅན','1-10'],[262,'','1-11'],[309,'','1-12'],
[314,'དེ་བཞིན་དུ་ཁྱིམ་བདག་དཔའ་སྦྱིན','1-14 1-15 1-16 1-17'],[316,'','1-13'],[362,'','1-18'],[384,'','1-19'],[430,'','1-20'],[477,'','1-21'],
[592,'','1-22'],[612,'','1-23'],[635,'','1-24 1-25 1-26 1-27 1-28 1-29 1-30 1-31'],[690,'','1-32'],[708,'','1-33'],[824,'','1-34'],[843,'','1-35'],
[945,'མངོན་ཤེས་མེད་པ་ལྡན་པའི','1-36 1-37'],[947,'','1-38'],[953,'','1-39'],[960,'','1-40'],[1013,'','1-41'],
[1016,'ད་ནི་ཐབས་དང་ཤེས་རབ་རྒྱས་པར','1-42'],[1033,'','1-43'],[1047,'','1-44 1-45'],[1068,'','1-46'],
[1086,'དེ་ལ་ཡོད་པ་སྐྱེ་བ','1-47'],[1121,'','1-48'],[1135,'','1-49'],[1156,'','1-50'],
[1199,'གལ་ཏེ་བདག་གིས་གཏན་ཚིགས','1-51'],[1199,'དེ་བས་ཆོས་རྣམས་མ་ལུས་པ','1-52'],[1201,'','1-53'],
[1242,'དེ་ལྟ་བུའི་རྣམ་པར་རྟོག་པ་སྤངས་པ','1-54'],[1242,'སྔར་བཀོད་པའི་གཞུང་དེ་དག','1-55 1-56 1-57 1-58'],
[1443,'','1-59'],[1485,'','1-60'],[1555,'སྔགས་མཐུ་ཉིད་ལས','1-61'],[1557,'དེ་ལྟ་བུའི་དངོས་གྲུབ་འབད་པ་མེད་པར','1-62'],
[1602,'དེ་ལྟར་བླ་མ་མཉེས་ཤིང','1-63'],[1604,'དང་པོ་སངས་རྒྱས་རྒྱུད་ཆེན་ལས','1-64 1-65 1-66'],[1645,'','1-67'],
[1671,'','1-68'],[1790,'','1-69'],[1842,'','1-70'],
);
# verse text per id
my (%V,%parts);
for my $u (@U) { my $id=$u->{id}; my @l=@{$u->{l}}; if ($split{$id}) { my $k=0; my $s='a'; for my $n (@{$split{$id}}) { $V{"$id$s"}=[@l[$k..$k+$n-1]]; push @{$parts{$id}},"$id$s"; $k+=$n; $s++ } die "lines $id" unless $k==@l } else { $V{$id}=\@l } }
# every unit/part used once
my @all=map { my $id=$_->{id}; $parts{$id} ? @{$parts{$id}} : $id } @U;
my %used; $used{$_}++ for map {split / /,$_->[2]} @G;
my @bad=((map {"missing/dup $_"} grep {($used{$_}//0)!=1} @all),(map {"unknown $_"} grep {!$V{$_}} keys %used));
# cuts
my %cut; my $prev=0; my $pp=-1;
for my $g (@G) { my($ln,$lead,$ids)=@$g; die "order $ln" if $ln<$prev; $pp=-1 if $ln>$prev; $prev=$ln; my $l=$C[$ln-1]; (my $n=$l)=~tr/\x{f0c}/\x{f0b}/; my $p=0;
  if ($lead ne '') { $p=index($n,$lead); push(@bad,"lead L$ln"),next if $p<0; push @bad,"lead not unique L$ln" if index($n,$lead,$p+1)>=0 }
  die "pos order $ln" unless $p>$pp; $pp=$p;
  push @bad,"empty line L$ln" unless $l=~/\S/;
  my $pre=substr($l,0,$p); my $k=$ln-1; while ($pre!~/\S/ && $k>0) { $k--; $pre=$C[$k] }
  push @bad,"no shad before L$ln $ids" unless $pre eq '---' || $pre=~/[\x{f0d}-\x{f14}]\s*$/ || $pre=~/[\x{f40}\x{f42}\x{f64}][\x{f72}\x{f74}\x{f7a}\x{f7c}]?\s*$/;
  print "note: no blank line before L$ln\n" if $lead eq '' && $C[$ln-2]=~/\S/;
  push @{$cut{$ln}},[$p,[split / /,$ids]]; }
die join("\n",@bad),"\n" if @bad;
sub link_of { my $id=shift; $id=~/[a-z]$/ ? "![[$copy#^$id]]" : "![[$root#^$id]]" }
my @out;
for my $ln (1..@C) { my $l=$C[$ln-1]; my $c=$cut{$ln}; if (!$c) { push @out,$l; next }
  my $from=0;
  for my $i (0..$#$c) { my($p,$ids)=@{$c->[$i]}; if ($p>$from) { (my $s=substr($l,$from,$p-$from))=~s/\s+$//; push @out,$s }
    push @out,'' if @out && $out[-1] ne ''; push @out,(map {link_of($_)} @$ids),''; $from=$p }
  push @out,substr($l,$from) }
sub enc { my $p=shift; utf8::encode($p); $p }
open my $raw,'<:raw','comm-snapshot.md' or die; my $crlf = do {local $/; <$raw>} =~ /\r\n/;
chdir '../../..' or die; my $dir="0-INBOX/$name"; mkdir enc($dir) unless -d enc($dir);
sub wr { my($f,$s)=@_; die "exists $f\n" if -e enc($f) && !$ENV{OVER}; $s=~s/\n/\r\n/g if $crlf; utf8::encode($s); open my $o,'>:raw',enc($f) or die "$f $!"; print $o $s; close $o }
wr("$dir/$name-transcluded.md", join("\n",@out)."\n");
my $cp="---\ntitle: ལམ་སྒྲོན། དུམ་བུ། དཀའ་འགྲེལ།\nsource_file: \"$root\"\nstage: split-root\nstatus: draft\n---\n\n";
for my $u (@U) { next unless $parts{$u->{id}}; for my $part (@{$parts{$u->{id}}}) { my @l=@{$V{$part}}; $l[-1].=" ^$part"; $cp.=join("\n",@l)."\n\n" } }
wr($copy,$cp);
# ---- verify from the written files
sub slurp { open my $h,'<:utf8',enc(shift) or die; local $/; my $t=<$h>; $t=~s/\r//g; $t }
my $t=slurp("$dir/$name-transcluded.md"); (my $a=$t)=~s/^!\[\[.*\n//mg; my $b=join("\n",@C); s/\s+//g for $a,$b; print $a eq $b ? "COMMENTARY TEXT UNCHANGED\n" : "TEXT DIFFERS\n";
my %ids; for my $f ($root,$copy) { $ids{"$f#^$_"}=1 for slurp($f)=~/ \^(\d+-\d+[a-z]?)$/mg }
my @links=$t=~/^!\[\[([^\]]+)\]\]/mg; print "embeds ",scalar(@links),", dead links ",scalar(grep {!$ids{$_}} @links),", split units ",scalar(keys %parts),"\n";
# each embedded line against the text that follows its group (next 40 lines)
sub sy { grep {length} split /[\x{f0b}\x{f0c}།\s༄༅༎༏༐༑༔]+/, shift }
my ($n,@low)=(0);
for my $g (@G) { my($ln,$lead,$ids)=@$g; (my $q=$C[$ln-1])=~tr/\x{f0c}/\x{f0b}/; my $p=$lead eq '' ? 0 : index($q,$lead); my $seg=join(' ',substr($C[$ln-1],$p),@C[$ln..($ln+39<$#C?$ln+39:$#C)]); my @s=sy($seg); my %bg; $bg{"$s[$_] $s[$_+1]"}=1 for 0..$#s-1;
  for my $id (split / /,$ids) { for my $line (@{$V{$id}}) { my @w=sy($line); next if @w<3; $n++; my $hit=grep {$bg{"$w[$_] $w[$_+1]"}} 0..$#w-1; my $r=$hit/(@w-1); push @low,sprintf("  L%d %s %.2f %s",$ln,$id,$r,$line) if $r<0.6 } } }
print "root lines checked $n, weak matches ",scalar(@low),"\n",map("$_\n",@low);
