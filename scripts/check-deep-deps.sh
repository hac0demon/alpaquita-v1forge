#!/bin/sh
set -e

echo "=== Checking dbus in repo ==="
ls -l /home/main/alpaquita-legacy-repo/*/x86_64/dbus* 2>/dev/null || true

echo "=== Checking util-linux in repo ==="
ls -l /home/main/alpaquita-legacy-repo/*/x86_64/util-linux* 2>/dev/null || true

echo "=== Checking Samba makedepends in alpaquita-aports ==="
samba_deps="acl-dev attr-dev bind-dev bison cups-dev dbus-dev docbook-xsl e2fsprogs-dev flex gnutls-dev icu-dev iniparser-dev jansson-dev libarchive-dev libcap-dev libtirpc-dev liburing-dev linux-pam-dev lmdb-dev musl-nscd-dev ncurses-dev openldap-dev perl perl-parse-yapp popt-dev py3-tdb py3-tevent python3-dev readline-dev rpcgen subunit-dev talloc-dev tdb-dev tevent-dev util-linux-dev zlib-dev py3-cryptography py3-dnspython py3-markdown py3-setproctitle tdb talloc tevent ldb"

for d in $samba_deps; do
    base=${d%%-dev}
    base=${base%%-tools}
    base=${base%%-libs}
    # find in alpaquita-aports
    res=$(find /home/main/alpaquita-aports -maxdepth 3 -type d -name "$base" 2>/dev/null || true)
    if [ -z "$res" ]; then
        # check alpine
        alp=$(find /home/main/aports -maxdepth 3 -type d -name "$base" 2>/dev/null || true)
        echo "MISSING IN ALPAQUITA: $base (Found in Alpine: $alp)"
    fi
done

echo "=== Checking Minidlna makedepends in alpaquita-aports ==="
minidlna_deps="ffmpeg flac libexif libid3tag libjpeg-turbo libogg libtool libvorbis sqlite zlib"
for d in $minidlna_deps; do
    res=$(find /home/main/alpaquita-aports -maxdepth 3 -type d -name "$d" 2>/dev/null || true)
    if [ -z "$res" ]; then
        alp=$(find /home/main/aports -maxdepth 3 -type d -name "$d" 2>/dev/null || true)
        echo "MISSING IN ALPAQUITA: $d (Found in Alpine: $alp)"
    fi
done

echo "=== Checking Avahi makedepends in alpaquita-aports ==="
avahi_deps="gdbm autoconf automake dbus expat gettext glib gobject-introspection libcap libdaemon libevent libtool py3-dbus py3-gobject3 py3-setuptools python3 python3-gdbm"
for d in $avahi_deps; do
    res=$(find /home/main/alpaquita-aports -maxdepth 3 -type d -name "$d" 2>/dev/null || true)
    if [ -z "$res" ]; then
        alp=$(find /home/main/aports -maxdepth 3 -type d -name "$d" 2>/dev/null || true)
        echo "MISSING IN ALPAQUITA: $d (Found in Alpine: $alp)"
    fi
done

echo "=== Checking nfs-utils makedepends in alpaquita-aports ==="
nfs_deps="bsd-compat-headers keyutils krb5 libcap libevent libtirpc libtool lvm2 openldap sqlite util-linux"
for d in $nfs_deps; do
    res=$(find /home/main/alpaquita-aports -maxdepth 3 -type d -name "$d" 2>/dev/null || true)
    if [ -z "$res" ]; then
        alp=$(find /home/main/aports -maxdepth 3 -type d -name "$d" 2>/dev/null || true)
        echo "MISSING IN ALPAQUITA: $d (Found in Alpine: $alp)"
    fi
done
