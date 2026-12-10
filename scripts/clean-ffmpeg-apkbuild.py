#!/usr/bin/env python3
import re

for path in ['/home/main/alpaquita-aports/testing/ffmpeg/APKBUILD', '/home/main/alpaquita-legacy-build/testing/ffmpeg/APKBUILD']:
    with open(path, 'r') as f:
        c = f.read()
    
    # Remove any case "$CARCH" blocks
    c = re.sub(r'case "\$CARCH" in.*?esac\n', '', c, flags=re.DOTALL)
    
    # Also in package(), let's check qt-faststart
    with open(path, 'w') as f:
        f.write(c)

print('Cleaned CARCH blocks from ffmpeg APKBUILD')
