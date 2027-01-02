#!/usr/bin/env perl
use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/../src/lib";
use Help4::DiskUsage::InstallSafety;
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use JSON::PP qw(encode_json);
use Test::More;
use POSIX qw(mkfifo);

my $root = tempdir(CLEANUP => 1);
chmod 0700, $root;
make_path("$root/plugin/bin", "$root/private", {mode => 0755});
my $file = "$root/plugin/bin/scanner";
open my $fh, '>', $file or die $!;
print {$fh} "fixture\n";
close $fh;
chmod 0755, $file;
my $targets = [{path => "$root/plugin", kind => 'tree'}, {path => "$root/new/config.json", kind => 'file'}];
sub audit { Help4::DiskUsage::InstallSafety::audit($targets, anchor => $root, uid => $>, @_) }
ok(audit()->{ok}, 'Safe existing tree and missing install targets pass');
ok(audit()->{objects_checked} >= 5, 'Ancestors and managed descendants inspected');
ok(!audit(uid => $> + 1)->{ok}, 'Foreign ownership denied');
chmod 0775, "$root/plugin/bin";
ok(!audit()->{ok}, 'Group-writable directory denied');
chmod 0755, "$root/plugin/bin";
chmod 0757, $file;
ok(!audit()->{ok}, 'World-writable executable denied');
chmod 0755, $file;
link $file, "$root/private/hardlink" or die $!;
ok(!audit()->{ok}, 'Hard-linked executable denied before overwrite');
unlink "$root/private/hardlink";
symlink "$root/private", "$root/plugin/link" or die $!;
ok(!audit()->{ok}, 'Managed tree symlink denied without traversal');
my $overlap = Help4::DiskUsage::InstallSafety::audit([
    {path => $file, kind => 'file'}, {path => "$root/plugin", kind => 'tree'}],
    anchor => $root, uid => $>);
ok(!$overlap->{ok}, 'Prior ancestor inspection cannot skip subsequent tree traversal');
unlink "$root/plugin/link";
symlink $file, "$root/plugin/leaf" or die $!;
ok(!audit()->{ok}, 'File symlink denied');
unlink "$root/plugin/leaf";
mkfifo("$root/plugin/fifo", 0600) or die $!;
ok(!audit()->{ok}, 'FIFO rejected without blocking open');
unlink "$root/plugin/fifo";
ok(!audit(limit => 2)->{ok}, 'Entry cap fails closed');
ok(!audit(depth => 1)->{ok}, 'Depth cap fails closed');
{
    no warnings 'redefine';
    my $clock = 0;
    local *Help4::DiskUsage::InstallSafety::monotonic_time = sub { ++$clock };
    ok(!audit(seconds => 0.5)->{ok}, 'Elapsed-time cap fails closed');
}
my $minimal = [{path => "$root/new", kind => 'file'}];
{
    no warnings 'redefine';
    my $calls = 0;
    local *Help4::DiskUsage::InstallSafety::monotonic_time = sub { ++$calls; return 0 };
    ok(Help4::DiskUsage::InstallSafety::audit($minimal, anchor => $root, uid => $>, limit => 2)->{ok},
        'Exact entry cap permits a safe final missing destination');
    is($calls, 4, 'Deadline, anchor, destination and final guard use the monotonic clock');
}
for my $elapsed (5, 6) {
    no warnings 'redefine';
    my $calls = 0;
    local *Help4::DiskUsage::InstallSafety::monotonic_time = sub {
        return ++$calls == 4 ? $elapsed : 0;
    };
    my $late = Help4::DiskUsage::InstallSafety::audit($minimal, anchor => $root, uid => $>, limit => 2);
    ok(!$late->{ok}, "Final metadata operation reaching elapsed $elapsed fails closed");
    is($calls, 4, 'Final deadline guard exercised after real metadata checks');
    is($late->{objects_checked}, 2, 'Deadline rejection does not exceed the exact entry cap');
    like(join('', @{$late->{errors}}), qr/inspection limit exceeded/, 'Deadline rejection is explicit');
}
{
    no warnings 'redefine';
    my $calls = 0;
    local *Help4::DiskUsage::InstallSafety::monotonic_time = sub {
        return ++$calls == 4 ? 4.999 : 0;
    };
    ok(Help4::DiskUsage::InstallSafety::audit($minimal, anchor => $root, uid => $>, limit => 2)->{ok},
        'Final metadata operation below deadline remains valid');
    is($calls, 4, 'Passing final clock check is exercised');
}
my $bounded = eval { audit(limit => 8193) };
ok(!$bounded && $@, 'Unbounded inspection configuration rejected');
symlink "$root/private", "$root/alias" or die $!;
my $ancestor = Help4::DiskUsage::InstallSafety::audit(
    [{path => "$root/alias/new/file", kind => 'file'}], anchor => $root, uid => $>);
ok(!$ancestor->{ok}, 'Symlink ancestor denied even for missing destination');
my $wrong = Help4::DiskUsage::InstallSafety::audit(
    [{path => "$file/new", kind => 'file'}], anchor => $root, uid => $>);
ok(!$wrong->{ok}, 'Regular-file ancestor denied');
for my $path ("$root/../outside", "$root/plugin//new", "$root/plugin\nnew", '/outside') {
    ok(!Help4::DiskUsage::InstallSafety::audit([{path => $path, kind => 'file'}],
        anchor => $root, uid => $>)->{ok}, 'Malformed or out-of-scope fixture target denied');
}
chmod 0777, $root;
ok(!audit()->{ok}, 'Writable installation anchor denied');
chmod 0700, $root;
ok(audit()->{ok}, 'Safe tree remains unchanged after denied inspections');
is(-s $file, 8, 'No executable writes performed');
my $production = Help4::DiskUsage::InstallSafety::targets();
is(scalar @$production, 11, 'All installer-owned destination trees and singleton files covered');
ok(!grep({$_->{path} =~ /home|tmp/} @$production), 'No customer home traversal');

subtest 'configuration survives installs and refused upgrades' => sub {
    my $path = "$root/private/config.json";
    my $release = 'https://example.invalid/candidate.tar.gz';
    my $manifest = 'https://example.invalid/update.json';
    my $read = sub { Help4::DiskUsage::InstallSafety::read_install_config($path) };
    my $apply = sub { Help4::DiskUsage::InstallSafety::install_config($path, $release, $manifest) };
    my $write = sub {
        open my $fh, '>:raw', $path or die $!;
        print {$fh} $_[0] or die $!;
        close $fh or die $!;
    };
    ok(!defined($read->()) && !-e $path, 'Read-only check accepts missing config without creating it');
    $apply->();
    my $fresh = $read->();
    is($fresh->{cpanel_refreshes_per_hour}, 3, 'Fresh install supplies defaults');
    is($fresh->{update_manifest_url}, $manifest, 'Fresh install uses selected channel');
    is((stat $path)[2] & 0777, 0644, 'Installed mode preserved');
    my $custom = {
        %$fresh, display_name => "Audit \x{e9}", cpanel_min_interval_seconds => 0,
        package_overrides => {custom => {cpanel_refreshes_per_hour => 1}},
        release_url => 'https://mirror.invalid/archive', update_manifest_url => 'https://mirror.invalid/channel',
    };
    $write->(encode_json($custom));
    $apply->();
    is_deeply($read->(), $custom, 'Preserve UTF-8, explicit zero, custom limits and URLs');
    $write->(encode_json({%$custom, release_url => 'https://github.com/Help4Network/help4-disk-usage/archive/refs/tags/v1.0.1.tar.gz'}));
    $apply->();
    is_deeply($read->(), {%$custom, release_url => $release}, 'Update the stock release URL only');

    for my $bad ('', '{"display_name":"private-label",', 'null', 'false', '0', '[]', '"value"',
        "{}\xff", '{}' . (' ' x (2 * 1024 * 1024))) {
        $write->($bad);
        my $ino = (stat $path)[1];
        for my $op ($read, $apply) {
            eval { $op->() };
            like($@, qr/\AExisting config\.json (?:must be a valid JSON object|exceeds 2 MiB)\n\z/,
                'Refusal reports only the config error, never file contents');
        }
        is((stat $path)[1], $ino, 'Refused config not replaced');
        open my $fh, '<:raw', $path or die $!;
        local $/;
        ok(<$fh> eq $bad, 'Rejected bytes unchanged');
        close $fh;
    }
    my $at_limit = '{"padding":"' . ('x' x (2 * 1024 * 1024 - 14)) . '"}';
    $write->($at_limit);
    ok($read->(), 'Read-only check accepts an object at the exact byte limit');
    eval { $apply->() };
    like($@, qr/Updated config\.json exceeds/, 'Refuse expanded output above the same limit');
    ok(encode_json($read->()) eq $at_limit, 'Original large object retained');

    unlink $path or die $!;
    symlink $file, $path or die $!;
    eval { $apply->() };
    like($@, qr/Unsafe existing config/, 'Refuse a linked config');
    ok(-l $path && -s $file == 8, 'Link and its target left alone');
};
done_testing;
