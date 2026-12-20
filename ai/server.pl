#!/usr/bin/perl
# Serves the Local AI page at http://localhost:8765.
# It only listens on this computer, so nothing else on your network can reach it.
use strict; use warnings;
use IO::Socket::INET; use File::Basename qw(dirname); use Cwd qw(abs_path);

my $port = $ENV{LOCALAI_PORT} || 8765;
my $root = dirname(abs_path($0));
my $url  = "http://localhost:$port/";
my %type = (html => 'text/html; charset=utf-8', js => 'text/javascript', css => 'text/css',
            svg => 'image/svg+xml', png => 'image/png', ico => 'image/x-icon', json => 'application/json');
sub open_page { system('open', $url) if $^O eq 'darwin' && !$ENV{LOCALAI_NO_OPEN} }

my $srv = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => $port, Listen => 20, ReuseAddr => 1);
unless ($srv) {
  if (IO::Socket::INET->new(PeerAddr => '127.0.0.1', PeerPort => $port, Timeout => 2)) {
    print "Local AI is already running at $url\n"; open_page(); exit 0;
  }
  die "Couldn't start Local AI on port $port: $!\n";
}
$SIG{PIPE} = 'IGNORE';
print "Local AI is running at $url\nKeep this window open. Press Ctrl+C to stop it.\n";
open_page();

sub reply {
  my ($c, $code, $msg, $ctype, $body, $head) = @_;
  print $c "HTTP/1.1 $code $msg\r\nContent-Type: $ctype\r\nContent-Length: " . length($body) .
    "\r\nCache-Control: no-cache\r\nX-Content-Type-Options: nosniff\r\nConnection: close\r\n\r\n";
  print $c $body unless $head;
}
while (my $c = $srv->accept) {
  binmode $c;
  eval {
    local $SIG{ALRM} = sub { die "slow\n" }; alarm 10;
    my $line = <$c> // die "empty\n";
    while (my $h = <$c>) { last if $h =~ /^\r?\n$/ }
    alarm 0;
    my ($method, $path) = $line =~ m{^(\w+) (\S+)} or die "bad\n";
    return reply($c, 405, 'Method Not Allowed', 'text/plain', "Only GET is allowed.\n") unless $method eq 'GET' || $method eq 'HEAD';
    $path =~ s/[?#].*//; $path =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
    $path = '/index.html' if $path eq '/';
    # Only plain file names in this folder, nothing above it.
    return reply($c, 404, 'Not Found', 'text/plain', "Not found.\n") unless $path =~ m{^/([\w.-]+)$} && $1 !~ /^\./ && -f "$root/$1";
    my $file = "$root/$1"; my ($ext) = $file =~ /\.(\w+)$/;
    open(my $f, '<:raw', $file) or return reply($c, 500, 'Error', 'text/plain', "Couldn't read the file.\n");
    my $body = do { local $/; <$f> }; close $f;
    reply($c, 200, 'OK', $type{lc($ext // '')} // 'application/octet-stream', $body, $method eq 'HEAD');
  };
  alarm 0; close $c;
}
