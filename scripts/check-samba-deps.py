#!/usr/bin/env python3
import subprocess

deps = [
    "acl-dev", "attr-dev", "bind-dev", "bison", "cups-dev", "dbus-dev", "docbook-xsl",
    "e2fsprogs-dev", "flex", "gnutls-dev", "icu-dev", "iniparser-dev", "jansson-dev",
    "libarchive-dev", "libcap-dev", "libtirpc-dev", "liburing-dev", "linux-pam-dev",
    "lmdb-dev", "ncurses-dev", "openldap-dev", "perl", "perl-parse-yapp", "popt-dev",
    "py3-tdb", "py3-tevent", "python3-dev", "readline-dev", "rpcgen", "talloc-dev",
    "tdb-dev", "tevent-dev", "util-linux-dev", "zlib-dev"
]

missing = []
for d in deps:
    res = subprocess.run(["apk", "search", "-x", d], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if not res.stdout.strip():
        missing.append(d)

print("Missing for Samba:", missing)
