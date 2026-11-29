#!/usr/bin/env bash
# perl installer that adds a PATH entry to ~/.profile
set -e
perl -e '
use strict; use warnings;
my $home=$ENV{HOME};
my $bin="$home/.local/bin";
mkdir "$home/.local" unless -d "$home/.local";
mkdir $bin unless -d $bin;
my $line="export PATH=\"$bin:\$PATH\"";
my $rc="$home/.profile";
my $has=0;
if (open my $r, "<", $rc) { while(<$r>){ $has=1 if index($_,$line)>=0 } close $r; }
unless($has){ open my $w, ">>", $rc or die $!; print $w "$line\n"; close $w; }
print "profile updated\n";
'
echo "perl installer finished"
