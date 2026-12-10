# Alpaquita V1Forge

**A legacy x86-64 installer and package workflow for Alpaquita Linux.**

V1Forge targets older 64-bit systems that implement the original x86-64 baseline, including the AMD E-350 and Intel Atom 330. Standard Alpaquita packages may use x86-64-v2 instructions, so this project provides an opt-in x86-64-v1 build profile and scripts for producing a portable installer and package repository.

## What is here

- `testing-legacy-x86_64/` — compiler profile, compatibility patches, and the staged build guide.
- `scripts/` — installer and repository build, update, and hosting helpers.
- `build-installer-iso.sh` — builds an Alpaquita installer ISO with an offline, signed APK repository.
- `glibc-sigemptyset.patch` — compatibility fix used by the legacy package build.
- `LEGACY-ISO-REMAINING.md` — build record and remaining hardware checks.

This repository contains V1Forge's project files. It does not vendor the Alpaquita `aports` tree or generated APK packages. Obtain the matching Alpaquita 25-lts sources in the Alpaquita build environment before using the package build scripts.

## Build environment

Build packages and the installer inside an Alpaquita Linux environment with `abuild`, `apk`, dracut, GRUB BIOS/EFI modules, and xorriso installed. The image script must run as root. From the Alpaquita WSL distribution, for example:

```sh
apk add dracut grub grub-bios grub-efi xorriso
APK_REPOSITORIES_FILE=/path/to/legacy-repositories \
  ABUILD_REPOSITORY=/path/to/x86_64-v1-repository \
  OUTPUT=/path/to/alpaquita-glibc-installer-x86_64.iso \
  ./build-installer-iso.sh
```

The default image includes the repositories configured in the build environment. For an x86-64-v1 installer, point `APK_REPOSITORIES_FILE` at repositories built for that baseline; the normal Alpaquita binary repositories are not a safe substitute. The generated ISO files are intentionally excluded from Git because they are large build artifacts.

## Package updates

Use `scripts/update-v1-repo.sh` in the Alpaquita build environment to rebuild changed or missing packages, refresh indexes, and synchronize the portable repository. See `testing-legacy-x86_64/README.md` for the staged build requirements and CPU compatibility checks. Package versions come from the Alpaquita `aports` checkout and custom APKBUILD recipes used by that build; update and rebuild them there before publishing a refreshed image.

## Hardware validation

Boot testing is still required on the AMD E-350 and Intel Atom 330. The remaining installer-flow checks are listed in `LEGACY-ISO-REMAINING.md`.
