use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $s,'<:utf8','segs.txt' or die; my @S; while(<$s>){ chomp; my($i,$L,$x)=split / /,$_,3; $S[$i]=[substr($L,1),$x] }
sub norm { my $x=shift; $x=~s/\x{f0c}/\x{f0b}/g; $x=~s/[།༑\s]//g; $x=~s/་+$//; $x }
open my $m,'<:utf8','snapshot.md' or die; local $/; my $all=norm(<$m>);
$/="\n"; open my $t,'<:utf8','tree.txt' or die;
my (@md,%kids,%last,$prev,@warn,@review); $prev=-1; my ($n,$maxd)=(0,0);
while(<$t>){ chomp; my($num,$i,$title)=split /\|/; my $flag=$title=~s/^\*//; $n++;
  my @p=split /\./,$num; my $d=@p; $maxd=$d if $d>$maxd;
  my $par=join '.',@p[0..$#p-1]; die "order of siblings $num" unless $p[-1]==++$kids{$par};
  die "no parent $num" if $d>1 && !$last{$par}; $last{$num}=1;
  die "anchor order $num $i<=$prev" unless $i>$prev; $prev=$i;
  my $k=norm($title); push @warn,"$num $title" if index($all,$k)<0;
  die "ending $num $title" unless ($title=~/[ཀགཤ]$/) || $title=~/།$/; 
  push @md,('   ' x ($d-1))."* $num $title";
  push @review,"$num L$S[$i][0] | $title  <=  ".substr($S[$i][1],0,75) }
open my $r,'>:utf8','review.txt'; print $r "$_\n" for @review;
my @one=grep {$kids{$_}==1} keys %kids;
my @f=glob('../../../1-SOURCES/Commentaries/*.md');
my $out="---\nsource_file: \"1-SOURCES/Commentaries/ལམ་སྒྲོན་འགྲེལ་པ་མར་གྱི་ཉིང་ཁུ།.md\"\nstage: toc-tree\ndate: 2026-12-26\nstatus: draft\n---\n\n## དཀར་ཆག\n\n".join("\n",@md)."\n";
my $dir='../../ལམ་སྒྲོན་འགྲེལ་པ་མར་གྱི་ཉིང་ཁུ།'; utf8::encode(my $pd=$dir); mkdir $pd;
utf8::encode(my $pf="$dir/ལམ་སྒྲོན་འགྲེལ་པ་མར་གྱི་ཉིང་ཁུ། TOC Tree.md"); open my $o,'>:utf8',$pf or die $!; print $o $out;
print "entries $n, depth $maxd, single-child parents ",scalar(@one),"\nnot verbatim in source:\n",map("$_\n",@warn);
