#!/bin/sh
set -eu
for apk in /tmp/alpa-legacy-closure/*.apk; do
	tar -xzOf "$apk" .PKGINFO | sed -n 's/^origin = //p'
done | sort -u | while IFS= read -r origin; do
	for section in core universe testing; do
		if [ -f "/home/main/alpaquita-aports/$section/$origin/APKBUILD" ]; then
			printf '%s %s/%s\n' "$origin" "$section" "$origin"
			break
		fi
	done
done
