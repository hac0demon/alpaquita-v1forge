#!/usr/bin/env python3
import os

apkbuild_content = """pkgname=mc6
pkgver=6.0.4
pkgrel=0
pkgdesc="M-Commander: A fork of GNU Midnight Commander with dynamic panel plugins"
url="https://github.com/blue-panels/mc6"
arch="all"
license="GPL-3.0-or-later"
# It replaces and provides 'mc' functionality, intentionally using the standard commands
provides="mc=$pkgver-r$pkgrel"
replaces="mc"
provider_priority=50
depends=""
makedepends="
	autoconf
	automake
	build-base
	gettext-dev
	git
	glib-dev
	libtool
	m4
	ncurses-dev
	perl
	pkgconf
	"
checkdepends="check-dev"
subpackages="$pkgname-doc"
source="$pkgname-$pkgver.tar.gz::https://github.com/blue-panels/mc6/releases/download/v$pkgver/$pkgname-$pkgver.tar.gz"
builddir="$srcdir/mc6-$pkgver"

prepare() {
	default_prepare
	./autogen.sh
}

build() {
	./configure \\
		--build=$CBUILD \\
		--host=$CHOST \\
		--prefix=/usr \\
		--sysconfdir=/etc \\
		--localstatedir=/var \\
		--mandir=/usr/share/man \\
		--infodir=/usr/share/info \\
		--with-screen=ncurses
	make
}

check() {
	make check
}

package() {
	make DESTDIR="$pkgdir" install
}

sha512sums="
5da63ddec7b4f3251996c8fc17c8108445c2f237877c58651e67170dc844d7972b314ddeedc542e4b93e6a61af8c16ab4ecca904e7a5b8ee6727378b0a2b5f5f  mc6-6.0.4.tar.gz
"
"""

for base in ['/home/main/alpaquita-aports/testing/mc6', '/home/main/alpaquita-legacy-build/testing/mc6']:
    os.makedirs(base, exist_ok=True)
    with open(os.path.join(base, 'APKBUILD'), 'w') as f:
        f.write(apkbuild_content)

print("Updated testing/mc6/APKBUILD with replaces=mc.")
