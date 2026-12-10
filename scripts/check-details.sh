#!/bin/sh
set -e

echo "=== util-linux packages in repo ==="
ls /home/main/alpaquita-legacy-repo/core/x86_64/ | grep -E 'blkid|fdisk|mount|smartcols|uuid|partx|sfdisk|wipefs' || true

echo "=== Checking dbus ISA ==="
tar -xzOf /home/main/alpaquita-legacy-repo/portable/x86_64/dbus-1.16.2-r1.apk usr/bin/dbus-daemon > /tmp/dbus-daemon
objdump -d /tmp/dbus-daemon 2>/dev/null | grep -E 'vmov|vpxor|crc32|popcnt|lzcnt|pblendw|ptest' | head -n 5 || echo "dbus: clean v1!"
rm -f /tmp/dbus-daemon

echo "=== Searching alpine for samba deps ==="
for p in talloc tevent tdb ldb iniparser subunit perl-parse-yapp py3-dnspython py3-setproctitle; do
    find /home/main/aports -maxdepth 3 -type d -name "$p"
done

echo "=== Searching alpine for minidlna deps ==="
for p in ffmpeg libid3tag libexif flac libvorbis libogg; do
    find /home/main/aports -maxdepth 3 -type d -name "$p"
done
