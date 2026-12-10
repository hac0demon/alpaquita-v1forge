#!/usr/bin/env python3
for path in ['/home/main/alpaquita-aports/universe/rsync/APKBUILD', '/home/main/alpaquita-legacy-build/universe/rsync/APKBUILD']:
    with open(path, 'r') as f:
        content = f.read()
    new_content = content.replace('https://download.samba.org/pub/rsync/rsync-$pkgver.tar.gz', 'https://download.samba.org/pub/rsync/src/rsync-$pkgver.tar.gz')
    with open(path, 'w') as f:
        f.write(new_content)
print('Updated rsync source URL successfully.')
