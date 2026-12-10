#!/bin/sh
set -e

for pkg in iniparser talloc tevent perl-parse-yapp; do
    echo "Copying $pkg..."
    rm -rf /home/main/alpaquita-aports/testing/$pkg /home/main/alpaquita-legacy-build/testing/$pkg
    cp -r /home/main/aports/main/$pkg /home/main/alpaquita-aports/testing/
    cp -r /home/main/aports/main/$pkg /home/main/alpaquita-legacy-build/testing/
done

chown -R main:main /home/main/alpaquita-aports/testing /home/main/alpaquita-legacy-build/testing
echo "Samba dependencies copied to testing."
