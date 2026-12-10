#!/usr/bin/env python3
import os

apkbuild_content = """# Maintainer: Slava Ivashkevich <hac0demon@gmail.com>
pkgname=mc6
pkgver=6.2.0
pkgrel=0
pkgdesc="M-Commander, a fork of GNU Midnight Commander with dynamic panel plugins"
url="https://github.com/blue-panels/mcommander"
arch="all"
license="GPL-3.0-or-later"
# Preserve the legacy V1 image's expected commands while tracking the renamed upstream project.
provides="mc=$pkgver-r$pkgrel"
replaces="mc"
provider_priority=50
makedepends="
	build-base
	gettext-dev
	glib-dev
	libarchive-dev
	meson
	ncurses-dev
	ninja
	perl
	python3
	slang-dev
	"
checkdepends="check-dev"
subpackages="$pkgname-doc"
source="$pkgname-$pkgver.tar.gz::https://github.com/blue-panels/mcommander/archive/refs/tags/v$pkgver.tar.gz"
builddir="$srcdir/mcommander-$pkgver"

build() {
	meson setup build --prefix=/usr --sysconfdir=/etc
	meson compile -C build
}

check() {
	meson test -C build --print-errorlogs
}

package() {
	DESTDIR="$pkgdir" meson install -C build
	cd "$pkgdir"/usr/bin
	ln -sf mcommander mc
	ln -sf mcedit6 mcedit
	ln -sf mview mcview
	ln -sf mcdiff6 mcdiff
}

sha512sums="
83057fd036bda4a45087579cf8daf9dfa92f7f1483b9329d5a24b9bf8204826ce514fc2d2691d3730b6c187e963fcb4cec35d500efa0547ff7eea71d45b3841c  mc6-6.2.0.tar.gz
"
"""

for base in ['/home/main/alpaquita-aports/testing/mc6', '/home/main/alpaquita-legacy-build/testing/mc6']:
    os.makedirs(base, exist_ok=True)
    with open(os.path.join(base, 'APKBUILD'), 'w') as f:
        f.write(apkbuild_content)

print("Updated testing/mc6/APKBUILD to M-Commander 6.2.0 with legacy command aliases.")
