#!/bin/sh
set -eu

PORTABLE_DIR="/home/main/alpaquita-legacy-repo/portable/x86_64"
CORE_DIR="/home/main/alpaquita-legacy-repo/core/x86_64"
CLOSURE_DIR="/tmp/alpa-legacy-closure"
FETCH_DIR="/tmp/test-fetch"
KEY="/home/main/.abuild/main-6a4df669.rsa"

mkdir -p "$PORTABLE_DIR"
rm -f "$PORTABLE_DIR"/*.apk "$PORTABLE_DIR"/APKINDEX*

# 1. Copy base closure packages
echo "==> Copying closure packages from $CLOSURE_DIR..."
cp "$CLOSURE_DIR"/*.apk "$PORTABLE_DIR/"

# 2. Copy grub packages if present in test-fetch
if [ -d "$FETCH_DIR" ]; then
    echo "==> Copying grub packages from $FETCH_DIR..."
    cp "$FETCH_DIR"/*.apk "$PORTABLE_DIR/"
fi

# 3. Overlay rebuilt v1 packages from core, resolving duplicate package names by keeping the v1 build
echo "==> Overlaying rebuilt v1 packages from $CORE_DIR..."
for v1_apk in "$CORE_DIR"/*.apk; do
    [ -f "$v1_apk" ] || continue
    v1_base=$(basename "$v1_apk")
    pkgname=$(echo "$v1_base" | sed -E 's/-[0-9].*//')
    
    # Remove any existing package with the same package name in portable
    for existing in "$PORTABLE_DIR"/"$pkgname"-[0-9]*.apk; do
        if [ -f "$existing" ]; then
            echo "Resolving duplicate: removing $(basename "$existing") in favor of v1 $v1_base"
            rm -f "$existing"
        fi
    done
    
    # Copy the v1 package
    cp "$v1_apk" "$PORTABLE_DIR/"
done

echo "==> Total packages in $PORTABLE_DIR: $(ls "$PORTABLE_DIR"/*.apk | wc -l)"

# 4. Generate index and sign
echo "==> Generating APKINDEX..."
apk index --description "Alpaquita x86_64-v1 portable repository" \
    --rewrite-arch x86_64 \
    -o "$PORTABLE_DIR/APKINDEX.tar.gz" \
    "$PORTABLE_DIR"/*.apk

echo "==> Signing APKINDEX..."
abuild-sign -k "$KEY" "$PORTABLE_DIR/APKINDEX.tar.gz"

echo "==> Verifying APKINDEX..."
tar -ztvf "$PORTABLE_DIR/APKINDEX.tar.gz" | head -n 5
echo "Done!"
