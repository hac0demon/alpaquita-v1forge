# Alpaquita Linux aports repository

This repository contains APKBUILD files, patches and scripts for all Alpaquita Linux packages.

Each git branch contains files for the corresponding Alpaquita Linux release.

## Usage

Building of packages is supported only in the Alpaquita Linux environment.

In order to build a package navigate to the directory containing its APKBUILD file and start
the build process with the `abuild` tool:

```sh
cd core/glibc
abuild -r
```

## Building an installer ISO

The x86_64 installer ISO boots Alpaquita's `distro-iso` dracut module, mounts the ISO, creates
the installer environment in RAM, and starts `distro-installer`. The ISO includes a signed,
offline APK repository containing the installer and its runtime dependencies. GRUB supports
BIOS and UEFI boot.

Install the image-building tools in the Alpaquita WSL distro:

```powershell
wsl.exe -d Alpaquita-Glibc -u root -- apk add dracut grub grub-bios grub-efi xorriso
```

The installer ISO uses Alpaquita's dracut-based installer flow, so the `testing/` packages in
this branch are not required to build the image. Run the builder as root:

```powershell
wsl.exe -d Alpaquita-Glibc -u root -- /home/main/alpaquita-aports/scripts/build-installer-iso.sh
```

The default output is `/home/main/alpaquita-glibc-installer-x86_64.iso`. Set `OUTPUT` to choose
another path, `APK_REPOSITORIES_FILE` to choose the Alpaquita package repositories,
`ABUILD_REPOSITORY` to add a local abuild repository, or `PACKAGER_PRIVKEY` and
`PACKAGER_PUBKEY` to select the key for the signed offline APK index.

## Midnight Commander and legacy x86_64 CPUs

`testing/mc` and `testing/gpm` provide the Midnight Commander sources and its optional console
mouse support. Build GPM before MC; the complete dependency list and commands are in
[`testing/legacy-x86_64/README.md`](testing/legacy-x86_64/README.md).

The installer ISO built from the normal Alpaquita repositories is not a legacy CPU image. The
AMD E-350 and Intel Atom 330 require an x86-64-v1 rebuild; the profile and staged rebuild plan
are documented in [`testing/legacy-x86_64/README.md`](testing/legacy-x86_64/README.md).

## More information

For documentation and support information, refer to [the official page](https://bell-sw.com/alpaquita-linux/).
