#!/usr/bin/env python3
for path in ['/home/main/alpaquita-aports/universe/rsync/APKBUILD', '/home/main/alpaquita-legacy-build/universe/rsync/APKBUILD']:
    with open(path, 'r') as f:
        content = f.read()
    if '--disable-roll-simd' not in content:
        new_content = content.replace('--disable-openssl', '--disable-openssl \\\n\t\t--disable-roll-simd')
        with open(path, 'w') as f:
            f.write(new_content)
print('Added --disable-roll-simd to rsync APKBUILD.')
