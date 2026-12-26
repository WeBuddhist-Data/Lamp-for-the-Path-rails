use strict; use warnings; use utf8; binmode STDOUT,':utf8';
require './lib.pl'; our (@C,@U);
my $name='ལམ་སྒྲོན་རྣམ་བཤད་དགའ་སྟོན།'; my $root='1-SOURCES/Text/ལམ་སྒྲོན།.md'; my $copy="0-INBOX/$name/ལམ་སྒྲོན། དུམ་བུ།.md";
my %split=('1-8'=>[2,2],'1-11'=>[3,2],'1-18'=>[2,2],'1-40'=>[2,2,2],'1-62'=>[2,4],'1-63'=>[2,2]);
# [commentary line, lead string for a cut inside a line ('' = before the line), units]
my @G=(
[119,'རྒྱ་གར་སྐད་དུ།','0-1'],[123,'བྱང་ཆུབ་སེམས་དཔའ་འཇམ་དཔལ','0-2'],
[127,'','1-1'],[167,'','1-2'],[176,'','1-3'],[190,'','1-4'],[224,'','1-5'],[278,'','1-6'],
[313,'','1-7 1-8a'],[334,'','1-8b 1-9'],[359,'','1-10 1-11a'],[380,'','1-11b'],[395,'','1-12'],[407,'','1-13'],
[419,'དཔའ་སྦྱིན་གྱིས་ཞུས','1-14 1-15 1-16 1-17'],[444,'','1-18a'],[456,'','1-18b'],[463,'','1-19'],[482,'','1-20'],[493,'','1-21'],
[517,'','1-23'],[530,'','1-22'],[541,'','1-24'],[548,'','1-25'],[558,'','1-26 1-27 1-28 1-29 1-30 1-31'],
[598,'','1-32'],[607,'','1-33'],[614,'','1-34 1-35 1-36 1-37'],[642,'','1-38'],[666,'','1-39 1-40a'],[680,'','1-40b'],[692,'','1-40c'],
[703,'','1-41'],[727,'','1-42'],[739,'','1-43'],[746,'','1-44'],[752,'','1-45'],[766,'','1-46'],[789,'','1-47'],[820,'','1-48'],[854,'','1-49'],
[880,'','1-50 1-51'],[921,'','1-52'],[928,'','1-53'],[941,'','1-54'],[979,'','1-55'],[986,'','1-56 1-57 1-58'],[1007,'','1-59'],[1019,'','1-60'],
[1031,'','1-61 1-62a'],[1045,'','1-62b 1-63a'],[1060,'','1-63b'],[1063,'དང་པོའི་སངས་རྒྱས་རྒྱུད','1-64 1-65 1-66'],[1085,'','1-67'],[1092,'','1-68'],
[1106,'བྱང་ཆུབ་ལམ་གྱི་སྒྲོན་མ་ལྔ','1-69'],[1108,'རྒྱ་གར་གྱི་མཁན་པོ','1-70'],
);
# verse text per id
my (%V,%parts);
for my $u (@U) { my $id=$u->{id}; my @l=@{$u->{l}}; if ($split{$id}) { my $k=0; my $s='a'; for my $n (@{$split{$id}}) { $V{"$id$s"}=[@l[$k..$k+$n-1]]; push @{$parts{$id}},"$id$s"; $k+=$n; $s++ } die "lines $id" unless $k==@l } else { $V{$id}=\@l } }
# every unit/part used once
my @all=map { my $id=$_->{id}; $parts{$id} ? @{$parts{$id}} : $id } @U;
my %used; $used{$_}++ for map {split / /,$_->[2]} @G;
my @bad=((map {"missing/dup $_"} grep {($used{$_}//0)!=1} @all),(map {"unknown $_"} grep {!$V{$_}} keys %used));
# cuts
my %cut; my $prev=0;
for my $g (@G) { my($ln,$lead,$ids)=@$g; die "order $ln" unless $ln>$prev; $prev=$ln; my $l=$C[$ln-1]; my $p=0;
  if ($lead ne '') { $p=index($l,$lead); push(@bad,"lead L$ln"),next if $p<0; push @bad,"lead not unique L$ln" if index($l,$lead,$p+1)>=0 }
  push @bad,"empty line L$ln" unless $l=~/\S/;
  my $pre=substr($l,0,$p); my $k=$ln-1; while ($pre!~/\S/ && $k>0) { $k--; $pre=$C[$k] }
  push @bad,"no shad before L$ln" unless $pre=~/[\x{f0d}-\x{f14}]\s*$/ || $pre=~/[\x{f40}\x{f42}\x{f64}][\x{f72}\x{f74}\x{f7a}\x{f7c}]?\s*$/;
  push @bad,"not blank before L$ln" if $lead eq '' && $C[$ln-2]=~/\S/;
  $cut{$ln}=[$p,[split / /,$ids]]; }
die join("\n",@bad),"\n" if @bad;
sub link_of { my $id=shift; $id=~/[a-z]$/ ? "![[$copy#^$id]]" : "![[$root#^$id]]" }
my @out;
for my $ln (1..@C) { my $l=$C[$ln-1]; my $c=$cut{$ln}; if (!$c) { push @out,$l; next }
  my($p,$ids)=@$c; if ($p>0) { (my $s=substr($l,0,$p))=~s/\s+$//; push @out,$s }
  push @out,'' if @out && $out[-1] ne ''; push @out,(map {link_of($_)} @$ids),''; push @out,substr($l,$p) }
sub enc { my $p=shift; utf8::encode($p); $p }
open my $raw,'<:raw','comm-snapshot.md' or die; my $crlf = do {local $/; <$raw>} =~ /\r\n/;
chdir '../../..' or die; my $dir="0-INBOX/$name"; mkdir enc($dir) unless -d enc($dir);
sub wr { my($f,$s)=@_; die "exists $f\n" if -e enc($f) && !$ENV{OVER}; $s=~s/\n/\r\n/g if $crlf; utf8::encode($s); open my $o,'>:raw',enc($f) or die "$f $!"; print $o $s; close $o }
wr("$dir/$name-transcluded.md", join("\n",@out)."\n");
my $cp="---\ntitle: ལམ་སྒྲོན། དུམ་བུ།\nsource_file: \"$root\"\nstage: split-root\nstatus: draft\n---\n\n";
for my $u (@U) { next unless $parts{$u->{id}}; for my $part (@{$parts{$u->{id}}}) { my @l=@{$V{$part}}; $l[-1].=" ^$part"; $cp.=join("\n",@l)."\n\n" } }
wr($copy,$cp);
# ---- verify from the written files
sub slurp { open my $h,'<:utf8',enc(shift) or die; local $/; my $t=<$h>; $t=~s/\r//g; $t }
my $t=slurp("$dir/$name-transcluded.md"); (my $a=$t)=~s/^!\[\[.*\n//mg; my $b=join("\n",@C); s/\s+//g for $a,$b; print $a eq $b ? "COMMENTARY TEXT UNCHANGED\n" : "TEXT DIFFERS\n";
my %ids; for my $f ($root,$copy) { $ids{"$f#^$_"}=1 for slurp($f)=~/ \^(\d+-\d+[a-z]?)$/mg }
my @links=$t=~/^!\[\[([^\]]+)\]\]/mg; print "embeds ",scalar(@links),", dead links ",scalar(grep {!$ids{$_}} @links),", split units ",scalar(keys %parts),"\n";
# each embedded line against the text that follows its group (next 40 lines)
sub sy { grep {length} split /[་།༌\s༄༅༎༏༐༑༔]+/, shift }
my ($n,@low)=(0);
for my $g (@G) { my($ln,$lead,$ids)=@$g; my $p=$cut{$ln}[0]; my $seg=join(' ',substr($C[$ln-1],$p),@C[$ln..($ln+39<$#C?$ln+39:$#C)]); my @s=sy($seg); my %bg; $bg{"$s[$_] $s[$_+1]"}=1 for 0..$#s-1;
  for my $id (split / /,$ids) { for my $line (@{$V{$id}}) { my @w=sy($line); next if @w<3; $n++; my $hit=grep {$bg{"$w[$_] $w[$_+1]"}} 0..$#w-1; my $r=$hit/(@w-1); push @low,sprintf("  L%d %s %.2f %s",$ln,$id,$r,$line) if $r<0.6 } } }
print "root lines checked $n, weak matches ",scalar(@low),"\n",map("$_\n",@low);
