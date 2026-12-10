#!/usr/bin/env python3
for path in ['/home/main/alpaquita-aports/universe/nfs-utils/APKBUILD', '/home/main/alpaquita-legacy-build/universe/nfs-utils/APKBUILD']:
    with open(path, 'r') as f:
        c = f.read()
    if '-Wno-error=unused-result' not in c:
        c = c.replace('build() {', 'build() {\n\texport CFLAGS="$CFLAGS -Wno-error=unused-result"')
        with open(path, 'w') as f:
            f.write(c)
print('Updated nfs-utils APKBUILD with -Wno-error=unused-result')
