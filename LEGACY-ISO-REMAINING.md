# Remaining steps: legacy x86-64-v1 installer ISO

## State

- Alpaquita WSL mounts C: and F: automatically after restoring `busybox-suid` (missing `/bin/bbsuid`) and installing `util-linux-misc`. A distro restart verified mount and Windows path translation.
- The isolated build tree is `/home/main/alpaquita-legacy-build`; its v1 profile is `testing/legacy-x86_64/abuild.conf`, and its package output is `/home/main/alpaquita-legacy-repo`.
- Dracut 107 builds after setting its build directory to `$srcdir/dracut-$pkgver`.
- Libaio’s tag `libaio-0.3.113` resolves to commit `1b18bfafc6a2f7b9fa2c6be77a95afed8b7be448`. Its release tarball was generated in `/var/cache/distfiles/libaio-0.3.113.tar.gz`; the isolated APKBUILD now uses its `libaio-0.3.113/` directory and updated checksum.
- `json-c` needs `CMAKE_POLICY_VERSION_MINIMUM=3.5`; `libxcrypt` has a local GCC warning compatibility flag in its isolated APKBUILD.
- The `linux-lts` 6.12.112-r0 kernel build completed successfully with generic x86-64-v1 flags.
- Rebuilt v1 packages were staged into `/home/main/alpaquita-legacy-repo/portable/x86_64` alongside the installer package closure and GRUB BIOS/EFI packages, resolving duplicates in favor of the v1 build.
- The repository index was generated and signed with the Alpaquita packager key (`main-6a4df669.rsa`).
- `build-installer-iso.sh` executed successfully with `INCLUDE_WHOLE_REPO=1` and `APK_REPOSITORIES_FILE=/home/main/legacy-empty-repositories`.
- The installer ISO image `alpaquita-glibc-installer-x86_64-v1.iso` has been generated and verified.

## Completed steps

1. **Package build completion**:
   `linux-lts` 6.12.112-r0 kernel and modules finished compiling and packaging into `/home/main/alpaquita-legacy-repo/core/x86_64`.

2. **Portable repository consolidation and signing**:
   Rebuilt v1 APKs were gathered into `/home/main/alpaquita-legacy-repo/portable/x86_64`, overlaying the installer closure packages and deduplicating package names. Signed with packager RSA key:
   ```sh
   apk index --description 'Alpaquita x86_64-v1 portable repository' --rewrite-arch x86_64 \
     -o /home/main/alpaquita-legacy-repo/portable/x86_64/APKINDEX.tar.gz \
     /home/main/alpaquita-legacy-repo/portable/x86_64/*.apk
   abuild-sign -k /home/main/.abuild/main-6a4df669.rsa \
     /home/main/alpaquita-legacy-repo/portable/x86_64/APKINDEX.tar.gz
   ```

3. **Installer ISO build**:
   Executed root-only `build-installer-iso.sh` using the signed offline portable repository:
   ```sh
   : > /home/main/legacy-empty-repositories
   APK_REPOSITORIES_FILE=/home/main/legacy-empty-repositories \
     ABUILD_REPOSITORY=/home/main/alpaquita-legacy-repo/portable \
     INCLUDE_WHOLE_REPO=1 \
     OUTPUT=/home/main/alpaquita-glibc-installer-x86_64-v1.iso \
     /home/main/alpaquita-aports/scripts/build-installer-iso.sh
   ```
   Output ISO also mirrored to Windows workspace: `C:\Users\ivss\moe\alpaquita\alpaquita-glibc-installer-x86_64-v1.iso`.

4. **BTRFS & F2FS Filesystem Integration**:
   - Rebuilt `btrfs-progs` (6.14-r0) and `f2fs-tools` (1.16.0-r4) from source targeting generic `x86-64-v1` (avoiding upstream SSE4.1/4.2 instructions).
   - Extracted `btrfs.ko.xz` into kernel modules tree and included `f2fs.ko.xz` from `linux-lts`.
   - Updated `build-installer-iso.sh` to include `btrfs-progs`, `f2fs-tools`, and dracut filesystem drivers (`btrfs`, `f2fs`).

5. **ISO verification**:
   - **File size**: 313,950,208 bytes (~299.4 MB)
   - **SHA256**: `44f57d89b9af10053a958952a45b1da937ba7b63511c0fa78c62c667a6c92082`
   - **El Torito**: Verified dual-boot support with xorriso:
     - BIOS boot image: `/boot/grub/i386-pc/eltorito.img` (MBR protective hybrid boot record)
     - UEFI boot image: `/efi.img`
   - **Kernel & Initramfs**:
     - Kernel: `/boot/vmlinuz-6.12.112-0-lts` (v1 baseline x86-64)
     - Initramfs: `/boot/initramfs-6.12.112-0-lts` generated with dracut, `distro-iso`, and `btrfs`/`f2fs` kernel drivers and user utilities (`/usr/sbin/btrfs`, `rd.driver.pre=btrfs`)
   - **Embedded repository**:
     - 248 packages embedded in `/apks/x86_64/` (including all `btrfs-progs*` and `f2fs-tools*` utilities)
     - Signed index `/apks/x86_64/APKINDEX.tar.gz` cryptographically verified with `main-6a4df669.rsa.pub` (`APKINDEX.tar.gz: OK`)

## To finish

1. **Hardware boot testing**:
   - Write the ISO to bootable media (USB stick via `dd` or Rufus in DD mode).
   - Boot on AMD E-350 (Bobcat / Family 14h) system to verify baseline instruction compatibility (absence of SIGILL from SSE4/AVX instructions).
   - Boot on Intel Atom 330 system to verify SSSE3-only compatibility.
   - Run installer flow to completion (`distro-installer`) and verify installed system boots with BTRFS, F2FS, or Ext4 root filesystems.

