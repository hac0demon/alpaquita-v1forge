# Portable x86_64 build profile (E-350 and Atom 330)

This profile targets the original x86_64 baseline (`-march=x86-64`), with generic
instruction scheduling. It is intended for AMD E-350 (Bobcat / Family 14h) and Intel Atom 330.
Both processors are 64-bit, but neither should be assumed to support x86-64-v2. Intel's Atom 330
datasheet lists SSE2, SSE3, and SSSE3. AMD Family 14h's GCC target lists SSE2, SSE3, SSSE3,
SSE4a, CX16, and ABM, but not SSE4.1/SSE4.2. GCC documents that Alpaquita currently configures
its x86_64 compiler default as x86-64-v2, so the regular repository packages and current installer
ISO should not be treated as compatible with these hosts.

The files here are an opt-in build profile, not a change to the normal Alpaquita compiler
defaults. Apply the profile patches in an isolated copy of this branch before rebuilding. They
avoid repeated GCC bootstrap stages, disable the unused sanitizer runtimes that do not compile
against this branch's glibc headers, and build Bash in GNU C17 mode for GCC 15 compatibility.
GCC still builds the C/C++ compiler and runtime libraries with x86-64-v1 flags.

```sh
git -C /home/main/alpaquita-aports worktree add /home/main/alpaquita-legacy-x86_64 25-lts
cd /home/main/alpaquita-legacy-x86_64
patch -p1 < /home/main/alpaquita-aports/testing/legacy-x86_64/x86-64-v1.patch
patch -p1 < /home/main/alpaquita-aports/testing/legacy-x86_64/gcc-single-stage.patch
patch -p1 < /home/main/alpaquita-aports/testing/legacy-x86_64/gcc-no-sanitizer.patch
patch -p1 < /home/main/alpaquita-aports/testing/legacy-x86_64/bash-gcc15-gnu17.patch
```

The patch includes changes for both `core/gcc/APKBUILD` and `core/glibc/APKBUILD`.

Use the profile for every `abuild` invocation in the portable build:

```sh
export ABUILD_CONF=/home/main/alpaquita-legacy-x86_64/testing/legacy-x86_64/abuild.conf
```

`ABUILD_CONF` is read after `/usr/share/abuild/default.conf`; it appends the baseline flags while
retaining Alpaquita's normal hardening flags. The patch changes GCC's configured default ISA and
glibc's explicitly overridden baseline CFLAGS. Glibc's `x86-64-v3` hwcaps copy is a separate
runtime-dispatched optimization; keep it only if the generic libc is rebuilt for x86-64-v1 and
verify that the dynamic loader selects it only on CPUs that advertise those features.

## Rebuild strategy

Do not use the standard binary repositories as dependencies for the final image. Many C/C++
packages inherit the current x86-64-v2 compiler default. Build on a newer x86_64 machine
(the existing WSL host is suitable as a build host), and publish a separate, signed repository for
the portable target.

1. Build a bootstrap toolchain and base repository with this profile: binutils, GCC, Linux
   headers, glibc, APK tools, shell/core utilities, and the tools needed to run `abuild`.
2. Install that bootstrap toolchain, rebuild GCC and glibc with the profile, then rebuild the
   target package set with the rebuilt toolchain. For a complete aports world this must be done in
   dependency order, with the growing target repository used for target dependencies. Keep the
   current WSL host and its build-only tools separate from the target sysroot.
3. For the installer, rebuild the dependency closure of the installed system, plus dracut,
   `linux-lts`, GRUB BIOS/EFI modules, and the installer. A complete rebuild of every package in
   `core/`, `universe/`, and `testing/` is much larger than necessary to create the installer.
4. Audit recipes that replace `CFLAGS`/`CXXFLAGS`, pass their own `-march`, build assembly or
   generated code, or bundle prebuilt binaries. Also cover non-GCC toolchains: Rust target
   features, Go (`GOAMD64=v1`), and third-party binaries need explicit review. `abuild`'s global
   flags do not override those cases.
5. Create an APK repository containing only the rebuilt target packages and their signed index.
   Point `APK_REPOSITORIES_FILE` at that repository when running
   `scripts/build-installer-iso.sh`. Install the rebuilt GRUB BIOS/EFI packages on the build host
   before ISO generation so `grub-mkrescue` embeds portable GRUB modules; its host-side executable
   may run on the newer build CPU.
6. Verify ELF ISA notes and disassembly for unexpected SSE4/AVX instructions, boot under a
   baseline x86_64 emulator, then test the installer and installed system on both physical CPUs.

This aports tree has package recipes and per-package `abuild` builds; it does not currently have a
single command that performs a clean, dependency-ordered, isolated rebuild of the entire world.
The staged toolchain/repository process above is required to avoid silently pulling x86-64-v2
dependencies from the regular repositories.

## Midnight Commander package set

`testing/mc` builds Midnight Commander with slang, SFTP, and GPM mouse support. `testing/gpm`
provides its optional console mouse library and daemon. The other build/runtime dependencies
(GLib, slang, libssh2, e2fsprogs, Perl, and `check`) already have recipes under `core/` or
`universe/` and binary packages in the configured Alpaquita repositories; duplicating them in
`testing/` would create conflicting package names.

Build GPM first, then MC:

```sh
cd /home/main/alpaquita-aports/testing/gpm && abuild -r -X
cd /home/main/alpaquita-aports/testing/mc && abuild -r -X
apk add --repository /home/main/.local/share/abuild/testing mc
```
