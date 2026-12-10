#!/usr/bin/env python3
import shutil, os

for pkg in ['py3-dnspython', 'py3-setproctitle']:
    src = f'/home/main/aports/main/{pkg}'
    for dst_base in ['/home/main/alpaquita-aports/testing', '/home/main/alpaquita-legacy-build/testing']:
        dst = f'{dst_base}/{pkg}'
        if os.path.exists(dst):
            shutil.rmtree(dst)
        shutil.copytree(src, dst)
        
        # In py3-setproctitle, remove musl-dev
        apkbuild = f'{dst}/APKBUILD'
        with open(apkbuild) as f:
            c = f.read()
        c = c.replace('musl-dev', '')
        with open(apkbuild, 'w') as f:
            f.write(c)

print('Copied py3-dnspython and py3-setproctitle successfully')
