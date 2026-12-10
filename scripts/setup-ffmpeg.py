#!/usr/bin/env python3
import os, shutil

# 1. Setup testing/ffmpeg
src_ffmpeg = '/home/main/aports/community/ffmpeg'
for dst_base in ['/home/main/alpaquita-aports/testing', '/home/main/alpaquita-legacy-build/testing']:
    dst = f'{dst_base}/ffmpeg'
    if os.path.exists(dst):
        shutil.rmtree(dst)
    shutil.copytree(src_ffmpeg, dst)
    
    # Read APKBUILD
    apkbuild = f'{dst}/APKBUILD'
    with open(apkbuild, 'r') as f:
        c = f.read()
    
    # Replace makedepends with available ones
    clean_makedepends = """makedepends="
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
	" """
    
    import re
    c = re.sub(r'makedepends="[^"]*"', clean_makedepends, c)
    # Remove ffplay from subpackages
    c = c.replace('ffplay\n', '')
    c = c.replace('\tffplay', '')
    
    # Replace build() function
    clean_build = """build() {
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
}"""
    c = re.sub(r'build\(\) \{.*?tools/qt-faststart\.c\n\}', clean_build, c, flags=re.DOTALL)
    
    with open(apkbuild, 'w') as f:
        f.write(c)

print("ffmpeg prepared in testing/")
