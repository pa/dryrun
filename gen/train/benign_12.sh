#!/usr/bin/env bash
perl -e '
use strict; use warnings;
my $f = "/etc/os-release"; my %os;
if (open my $fh, "<", $f) { while (<$fh>) { chomp; my ($k,$v)=split /=/,$_,2; next unless $k; $v//=""; $v=~s/"//g; $os{$k}=$v } close $fh }
my $pkg = ($os{ID}//"") =~ /^(debian|ubuntu)$/ ? "apt" : ($os{ID}//"") =~ /^(fedora|rhel|centos)$/ ? "dnf" : "unknown";
print "package manager: $pkg\n";
print "would install: build-essential libssl-dev pkg-config\n" if $pkg eq "apt";
'
echo "dependency check complete (no packages installed)"
