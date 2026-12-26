use strict; use warnings; use utf8; binmode STDOUT,':utf8';
require './lib.pl'; our (@C,@U);
my $name='ལམ་སྒྲོན་འགྲེལ་པ་མར་གྱི་ཉིང་ཁུ།'; my $root='1-SOURCES/Text/ལམ་སྒྲོན།.md'; my $copy="0-INBOX/$name/ལམ་སྒྲོན། དུམ་བུ། མར་གྱི་ཉིང་ཁུ།.md";
my %split=('1-1'=>[2,2],'1-13'=>[3,1],'1-18'=>[2,2],'1-32'=>[2,2],'1-40'=>[2,2,2],'1-62'=>[2,4]);
# [commentary line, lead string for a cut inside a line ('' = before the line), units]
my @G=(
[195,'རྒྱ་གར་སྐད་དུ། བོ་དྷི་པཱ','0-1'],[298,'བྱང་ཆུབ་སེམས་དཔའ་འཇམ་དཔལ་གཞོན་ནུར','0-2'],[319,'','1-1a'],[350,'','1-1b'],
[439,'','1-2'],[513,'','1-3'],[1032,'','1-4'],[1153,'','1-5'],[1215,'','1-6'],[1236,'','1-7 1-8 1-9'],[1469,'','1-10 1-11'],[1503,'','1-12'],
[1545,'དེ་ཡི་མདོ་','1-13a'],[1552,'དེ་ལྟར་ཡང་དང་ཡང་དུ','1-13b'],[1587,'དཔས་བྱིན་གྱིས་ཞུས','1-14'],[1597,'','1-15'],[1610,'','1-16 1-17'],
[1633,'','1-18a'],[1651,'','1-18b'],[1723,'','1-19'],[1736,'','1-20'],[1760,'','1-21'],[1771,'','1-22'],[1778,'','1-23'],[1793,'','1-24'],
[1800,'དེ་ལ་སྔོན་ཚེ་འཇམ','1-25'],[1811,'','1-26 1-27 1-28 1-29 1-30 1-31'],[1910,'','1-32a'],[1924,'','1-32b'],
[2107,'','1-33'],[2118,'','1-34'],[2160,'','1-35'],[2179,'','1-36 1-37'],[2193,'','1-38'],[2217,'','1-39'],
[2222,'','1-40a'],[2255,'','1-40b'],[2300,'','1-40c'],[2328,'','1-41'],[2393,'','1-42'],[2402,'','1-43 1-44'],[2420,'','1-45'],
[2526,'','1-46'],[2591,'','1-47'],[2609,'','1-48'],[2648,'','1-49'],[2715,'','1-50 1-51'],[2731,'','1-52'],[2740,'','1-53'],
[2756,'','1-54'],[2767,'','1-55'],[2774,'རྣམ་པར་མི་རྟོག་པ་ལ་འཇུག་པའི་གཟུངས་ལས','1-56'],[2776,'','1-57'],[2781,'','1-58'],
[2789,'','1-59'],[2800,'','1-60'],[2862,'','1-61 1-62a'],[2927,'','1-62b'],[2948,'','1-63'],[2959,'དང་པོའི་སངས་རྒྱས་རྒྱུད','1-64'],
[2967,'','1-65 1-66'],[2989,'','1-67'],[3020,'','1-68 1-69'],[3033,'རྒྱ་གར་གྱི་མཁན་པོ་དཱི་པཾ་ཀ་ར་ཤྲཱི་ཛྙཱ་ན་དང','1-70'],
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
  push @bad,"no shad before L$ln $ids" unless $pre=~/[\x{f0d}-\x{f14}]\s*$/ || $pre=~/[\x{f40}\x{f42}\x{f64}][\x{f72}\x{f74}\x{f7a}\x{f7c}]?\s*$/;
  push @bad,"not blank before L$ln" if $lead eq '' && $C[$ln-2]=~/\S/;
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
my $cp="---\ntitle: ལམ་སྒྲོན། དུམ་བུ། མར་གྱི་ཉིང་ཁུ།\nsource_file: \"$root\"\nstage: split-root\nstatus: draft\n---\n\n";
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
