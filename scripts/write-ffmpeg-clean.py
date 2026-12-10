#!/usr/bin/env python3
content = """pkgname=ffmpeg
pkgver=8.1.2
pkgrel=0
pkgdesc="Complete and free Internet live audio and video broadcasting solution for Linux/Unix"
url="https://ffmpeg.org/"
arch="all"
license="GPL-2.0-or-later AND LGPL-2.1-or-later"
makedepends="
	alsa-lib-dev
	bzip2-dev
	coreutils
	freetype-dev
	libvorbis-dev
	libwebp-dev
	libxml2-dev
	nasm
	openssl-dev
	opus-dev
	zlib-dev
	"
subpackages="
	$pkgname-dev
	$pkgname-doc
	$pkgname-libavcodec
	$pkgname-libavdevice
	$pkgname-libavfilter
	$pkgname-libavformat
	$pkgname-libavutil
	$pkgname-libswresample
	$pkgname-libswscale
	$pkgname-libs
	"
source="https://ffmpeg.org/releases/ffmpeg-$pkgver.tar.xz
	add-av_stream_get_first_dts-for-chromium.patch
	posix-ioctl.patch
	"
options="!check"

build() {
	./configure \\
		--prefix=/usr \\
		--disable-debug \\
		--disable-stripping \\
		--enable-avfilter \\
		--enable-gpl \\
		--enable-version3 \\
		--enable-pic \\
		--enable-shared \\
		--disable-static \\
		--enable-pthreads \\
		--enable-openssl \\
		--enable-libvorbis \\
		--enable-libopus \\
		--enable-libwebp \\
		--enable-libxml2 \\
		--enable-libfreetype \\
		--enable-zlib \\
		--enable-bzlib \\
		--enable-alsa \\
		--optflags="-O2" \\
		--disable-avx \\
		--disable-avx2 \\
		--disable-avx512
	make
	${CC:-gcc} -o tools/qt-faststart $CFLAGS $LDFLAGS tools/qt-faststart.c
}

package() {
	make DESTDIR="$pkgdir" install install-man
	install -D -m755 tools/qt-faststart "$pkgdir/usr/bin/qt-faststart"
}

doc() {
	default_doc
	amove usr/share/ffmpeg/examples
}

libavcodec() {
	pkgdesc="$pkgdesc (libavcodec library)"
	amove usr/lib/libavcodec.so.*
}

libavdevice() {
	pkgdesc="$pkgdesc (libavdevice library)"
	amove usr/lib/libavdevice.so.*
}

libavfilter() {
	pkgdesc="$pkgdesc (libavfilter library)"
	amove usr/lib/libavfilter.so.*
}

libavformat() {
	pkgdesc="$pkgdesc (libavformat library)"
	amove usr/lib/libavformat.so.*
}

libavutil() {
	pkgdesc="$pkgdesc (libavutil library)"
	amove usr/lib/libavutil.so.*
}

libswresample() {
	pkgdesc="$pkgdesc (libswresample library)"
	amove usr/lib/libswresample.so.*
}

libswscale() {
	pkgdesc="$pkgdesc (libswscale library)"
	amove usr/lib/libswscale.so.*
}

libs() {
	pkgdesc="compat hack for all ffmpeg libs"
	mkdir -p "$subpkgdir"
	depends="
		$pkgname-libavcodec=$pkgver-r$pkgrel
		$pkgname-libavdevice=$pkgver-r$pkgrel
		$pkgname-libavfilter=$pkgver-r$pkgrel
		$pkgname-libavformat=$pkgver-r$pkgrel
		$pkgname-libavutil=$pkgver-r$pkgrel
		$pkgname-libswresample=$pkgver-r$pkgrel
		$pkgname-libswscale=$pkgver-r$pkgrel
		"
}

sha512sums="
b3adc16fe426217bb607da01c4137cee0a9788fc08e077874336db185d2b7287746a7dc94cf0181ea92cd8afcdb06094ee9456e2986112354f84538cb9a5ed0b  ffmpeg-8.1.2.tar.xz
0c2284bc053c92478ce6e3665e03273cb93926534c6f927eb60e060c7770c68dca12724853adbcac03c4a58df81f2de938d54e82f43c7e789d345bed872ffc69  add-av_stream_get_first_dts-for-chromium.patch
790b3ea796855f0572531eec8bb436f8ae2b894e29ea7fa2bf7fcddbbc1a58da5c403b366bc116729b92da54ca6d74c82df3bb71c5069e41ae8540a38f7151ae  posix-ioctl.patch
"
"""

for base in ['/home/main/alpaquita-aports/testing/ffmpeg', '/home/main/alpaquita-legacy-build/testing/ffmpeg']:
    with open(f'{base}/APKBUILD', 'w') as f:
        f.write(content)

print("Wrote clean ffmpeg APKBUILD")
