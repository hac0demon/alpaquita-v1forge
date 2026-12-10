#!/usr/bin/env python3
for path in ['/home/main/alpaquita-aports/testing/samba/APKBUILD', '/home/main/alpaquita-legacy-build/testing/samba/APKBUILD']:
    with open(path, 'r') as f:
        c = f.read()
    c = c.replace('--without-subunit', '')
    with open(path, 'w') as f:
        f.write(c)
print('Removed --without-subunit from samba APKBUILD.')
