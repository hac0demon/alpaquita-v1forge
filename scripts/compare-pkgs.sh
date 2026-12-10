#!/bin/sh
set -eu

echo "=== Overwrite with V1 ==="
for f in /tmp/alpa-legacy-closure/*.apk; do
    b=$(basename "$f")
    pkg=$(echo "$b" | sed 's/-[0-9].*//')
    matched=$(ls /home/main/alpaquita-legacy-repo/core/x86_64/"$pkg"-[0-9]*.apk 2>/dev/null || true)
    if [ -n "$matched" ]; then
        echo "REPLACED: $b -> $(basename "$matched")"
    else
        echo "FROM_CLOSURE: $b"
    fi
done
