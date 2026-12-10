#!/bin/sh
set -e
targets="dbus avahi util-linux smartmontools rsync samba nfs-utils minidlna hdparm"

echo "=== Searching in /home/main/alpaquita-aports ==="
for p in $targets; do
    res=$(find /home/main/alpaquita-aports -maxdepth 3 -type d -name "$p" 2>/dev/null || true)
    if [ -n "$res" ]; then
        echo "ALPAQUITA: $p -> $res"
    else
        echo "ALPAQUITA: $p -> NOT FOUND"
    fi
done

echo ""
echo "=== Searching in /home/main/aports ==="
for p in $targets; do
    res=$(find /home/main/aports -maxdepth 3 -type d -name "$p" 2>/dev/null || true)
    if [ -n "$res" ]; then
        echo "ALPINE: $p -> $res"
    else
        echo "ALPINE: $p -> NOT FOUND"
    fi
done

echo ""
echo "=== Checking what is already in /home/main/alpaquita-legacy-repo ==="
for p in $targets; do
    res=$(find /home/main/alpaquita-legacy-repo -name "${p}-[0-9]*.apk" 2>/dev/null || true)
    if [ -n "$res" ]; then
        echo "REPO: $p -> $res"
    else
        echo "REPO: $p -> NOT FOUND"
    fi
done
