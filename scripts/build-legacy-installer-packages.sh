#!/bin/sh
set -eu

# Rebuild the runtime closure of the installer image for x86-64-v1.
tree=${APORTS_TREE:-$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)}
profile=${ABUILD_CONF:-$tree/testing/legacy-x86_64/abuild.conf}
export ABUILD_CONF=$profile
export REPODEST=${REPODEST:-/home/main/alpaquita-legacy-repo}
export PACKAGER_PRIVKEY=${PACKAGER_PRIVKEY:-/home/main/.abuild/main-6a4df669.rsa}

packages="
glibc gcc
apk-tools bash bonding bridge busybox bzip2 ca-certificates cryptsetup dbus
distro-base distro-baselayout distro-installer distro-keys dosfstools
dracut e2fsprogs eudev expat hwdata ifupdown-ng inih json-c kmod libaio libcap
libeconf libffi libnl3 libxcrypt linux-lts lvm2 mdadm mpdecimal ncurses openrc
openssl parted pcsc-lite popt py3-attrs py3-passlib py3-typing-extensions py3-urwid
py3-wcwidth py3-yaml python3 readline sqlite tzdata udev-init-scripts userspace-rcu
util-linux wpa_supplicant xfsprogs xz yaml zlib zstd
"

for pkg in $packages; do
	builddir=
	for section in core universe testing; do
		if [ -f "$tree/$section/$pkg/APKBUILD" ]; then
			builddir=$tree/$section/$pkg
			break
		fi
	done
	if [ -z "$builddir" ]; then
		echo "No APKBUILD found for installer dependency origin: $pkg" >&2
		exit 1
	fi
	echo "==> Building $pkg from $builddir"
	if [ "$pkg" = gcc ]; then
		(cd "$builddir" && LANG_ADA=false LANG_D=false LANG_FORTRAN=false \
			LANG_GO=false LANG_OBJC=false LANG_JIT=false abuild -r -X)
	else
		(cd "$builddir" && abuild -r -X)
	fi
done
