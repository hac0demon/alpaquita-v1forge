#!/bin/sh
set -eu

# Build an x86_64 Alpaquita installer ISO using the distro-iso dracut module.
# Run as root inside the Alpaquita WSL distro.
if [ "$(id -u)" -ne 0 ]; then
	echo "Run this script as root inside the Alpaquita WSL distro." >&2
	exit 1
fi

arch=${ARCH:-x86_64}
repos_file=${APK_REPOSITORIES_FILE:-/etc/apk/repositories}
keys_dir=${APK_KEYS_DIR:-/etc/apk/keys}
local_repo=${ABUILD_REPOSITORY:-/home/main/.local/share/abuild/testing}
privkey=${PACKAGER_PRIVKEY:-/home/main/.abuild/main-6a4df669.rsa}
pubkey=${PACKAGER_PUBKEY:-${privkey}.pub}
out=${OUTPUT:-/home/main/alpaquita-glibc-installer-${arch}.iso}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM

for cmd in apk dracut grub-mkrescue xorriso cpio gzip abuild-sign; do
	command -v "$cmd" >/dev/null || { echo "Missing required command: $cmd" >&2; exit 1; }
done
[ -r "$repos_file" ] && [ -d "$keys_dir" ] || { echo "APK repositories or keys unavailable." >&2; exit 1; }
[ -r "$privkey" ] && [ -r "$pubkey" ] || { echo "APK signing key pair not found; set PACKAGER_PRIVKEY and PACKAGER_PUBKEY." >&2; exit 1; }

root=$work/root
iso=$work/iso
mkdir -p "$root/etc/apk/keys" "$root/etc/apk/cache" "$iso/apks/$arch" "$iso/boot/grub"
cp "$repos_file" "$root/etc/apk/repositories"
cp "$keys_dir"/* "$root/etc/apk/keys/"
cp "$pubkey" "$root/etc/apk/keys/"

set -- --root "$root" --initdb --arch "$arch" --keys-dir "$root/etc/apk/keys" --repositories-file "$root/etc/apk/repositories"
if [ -f "$local_repo/$arch/APKINDEX.tar.gz" ]; then
	set -- "$@" --repository "$local_repo"
fi
apk "$@" add distro-base distro-keys distro-installer busybox distro-baselayout eudev e2fsprogs partx linux-lts dracut grub-bios grub-efi btrfs-progs f2fs-tools

# Put all installer packages in a signed offline repository on the ISO.
if [ "${INCLUDE_WHOLE_REPO:-0}" = 1 ]; then
	cp "$local_repo/$arch"/*.apk "$iso/apks/$arch/"
else
	apk fetch --root "$root" --repository "$local_repo" --recursive --link --output "$iso/apks/$arch" \
		distro-base distro-keys distro-installer busybox distro-baselayout eudev e2fsprogs partx linux-lts grub-bios grub-efi btrfs-progs f2fs-tools
fi
apk index --root "$root" --description "Alpaquita installer $arch" --rewrite-arch "$arch" \
	--index "$iso/apks/$arch/APKINDEX.tar.gz" --output "$iso/apks/$arch/APKINDEX.tar.gz" \
	"$iso/apks/$arch"/*.apk
abuild-sign -k "$privkey" "$iso/apks/$arch/APKINDEX.tar.gz"

kernel=$(find "$root/lib/modules" -mindepth 1 -maxdepth 1 -type d | sort | tail -n 1)
[ -n "$kernel" ] || { echo "linux-lts did not install kernel modules." >&2; exit 1; }
kver=${kernel##*/}
kernel_image=$(find "$root/boot" -maxdepth 1 -type f -name 'vmlinuz*' | sort | head -n 1)
[ -n "$kernel_image" ] || { echo "linux-lts did not install a kernel image." >&2; exit 1; }
cp "$kernel_image" "$iso/boot/vmlinuz-$kver"

# Ensure btrfs.ko is available in the installer kernel modules directory
if [ ! -f "$root/lib/modules/$kver/kernel/fs/btrfs/btrfs.ko.xz" ]; then
	mkdir -p "$root/lib/modules/$kver/kernel/fs/btrfs"
	extra_apk=$(ls "$local_repo/$arch"/linux-lts-extra-modules-*.apk 2>/dev/null | head -n 1 || true)
	if [ -n "$extra_apk" ] && [ -f "$extra_apk" ]; then
		tar -xzOf "$extra_apk" "lib/modules/$kver/kernel/fs/btrfs/btrfs.ko.xz" > "$root/lib/modules/$kver/kernel/fs/btrfs/btrfs.ko.xz" 2>/dev/null || true
		if [ -s "$root/lib/modules/$kver/kernel/fs/btrfs/btrfs.ko.xz" ]; then
			depmod -a -b "$root" "$kver"
		fi
	fi
fi

# The distro-iso dracut module mounts the ISO, seeds an offline APK repo,
# installs distro-installer into tmpfs, and starts the installer on tty1.
drivers="squashfs loop iso9660 sr_mod sd_mod usb_storage btrfs f2fs"
dracut --force --no-hostonly --kver "$kver" --kmoddir "$kernel" \
	--sysroot "$root" --add distro-iso --add-drivers "$drivers" \
	"$iso/boot/initramfs-$kver"

cat > "$iso/boot/grub/grub.cfg" <<GRUB
set timeout=5
set default=0
menuentry "Alpaquita Linux Installer (glibc)" {
    linux /boot/vmlinuz-$kver root=LABEL=ISOIMAGE modules=loop,squashfs,sd-mod,usb-storage quiet
    initrd /boot/initramfs-$kver
}
GRUB

if [ -d "$root/usr/lib/grub" ]; then
	mount --bind "$root/usr/lib/grub" /usr/lib/grub 2>/dev/null || true
fi
mkdir -p "$(dirname "$out")"
grub-mkrescue --output="$out" "$iso"
umount /usr/lib/grub 2>/dev/null || true
printf 'Created installer ISO: %s\n' "$out"
