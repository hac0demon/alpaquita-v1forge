#!/bin/sh
set -e

echo "=== Copying absent packages to testing ==="
for pkg in smartmontools hdparm; do
    echo "Copying $pkg..."
    rm -rf /home/main/alpaquita-aports/testing/$pkg /home/main/alpaquita-legacy-build/testing/$pkg
    cp -r /home/main/aports/main/$pkg /home/main/alpaquita-aports/testing/
    cp -r /home/main/aports/main/$pkg /home/main/alpaquita-legacy-build/testing/
done

echo "Copying minidlna..."
rm -rf /home/main/alpaquita-aports/testing/minidlna /home/main/alpaquita-legacy-build/testing/minidlna
cp -r /home/main/aports/community/minidlna /home/main/alpaquita-aports/testing/
cp -r /home/main/aports/community/minidlna /home/main/alpaquita-legacy-build/testing/

echo "Copying samba..."
rm -rf /home/main/alpaquita-aports/testing/samba /home/main/alpaquita-legacy-build/testing/samba
cp -r /home/main/aports/main/samba /home/main/alpaquita-aports/testing/
cp -r /home/main/aports/main/samba /home/main/alpaquita-legacy-build/testing/

chown -R main:main /home/main/alpaquita-aports/testing /home/main/alpaquita-legacy-build/testing
echo "Done copying. Verifying:"
ls -d /home/main/alpaquita-aports/testing/*
