#!/bin/sh
set -e

check_pkg() {
    name="$1"
    dir="$2"
    echo "=========================================="
    echo "PACKAGE: $name (at $dir)"
    echo "=========================================="
    if [ -f "$dir/APKBUILD" ]; then
        (
            pkgname=""
            pkgver=""
            pkgrel=""
            depends=""
            makedepends=""
            subpackages=""
            . "$dir/APKBUILD"
            echo "pkgname: $pkgname"
            echo "pkgver-pkgrel: $pkgver-$pkgrel"
            echo "depends: $depends"
            echo "makedepends: $makedepends"
            echo "subpackages: $subpackages"
        )
    else
        echo "NO APKBUILD FOUND"
    fi
}

check_pkg "dbus" "/home/main/alpaquita-aports/core/dbus"
check_pkg "avahi" "/home/main/alpaquita-aports/universe/avahi"
check_pkg "util-linux" "/home/main/alpaquita-aports/core/util-linux"
check_pkg "smartmontools" "/home/main/aports/main/smartmontools"
check_pkg "rsync" "/home/main/alpaquita-aports/universe/rsync"
check_pkg "samba" "/home/main/aports/main/samba"
check_pkg "nfs-utils" "/home/main/alpaquita-aports/universe/nfs-utils"
check_pkg "minidlna" "/home/main/aports/community/minidlna"
check_pkg "hdparm" "/home/main/aports/main/hdparm"
