#!/bin/sh
set -eu

# ==============================================================================
# update-v1-repo.sh
# Rebuild modified APKBUILDs using the x86-64-v1 profile, prune obsolete packages,
# and re-sign repository indexes (core, universe, testing, portable).
# ==============================================================================

APORTS_TREE=${APORTS_TREE:-/home/main/alpaquita/aports}
REPODEST=${REPODEST:-/home/main/alpaquita-legacy-repo}
ABUILD_CONF=${ABUILD_CONF:-$APORTS_TREE/testing/legacy-x86_64/abuild.conf}
PACKAGER_PRIVKEY=${PACKAGER_PRIVKEY:-/home/main/.abuild/main-6a4df669.rsa}
ARCH=${ARCH:-x86_64}
SYNC_PORTABLE=${SYNC_PORTABLE:-1}

export ABUILD_CONF REPODEST PACKAGER_PRIVKEY
export CMAKE_POLICY_VERSION_MINIMUM=3.5

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [SECTION/PKG...]

Rebuilds packages with x86-64-v1 profile when APKBUILDs change, and updates repo indexes.

Modes:
  --git [RANGE]       Detect changed APKBUILDs from git diff (default range: HEAD~1..HEAD)
  --outdated          Scan package list and rebuild packages whose current APKBUILD
                      version is missing from REPODEST
  --index-only        Only regenerate and re-sign APKINDEX for all repo sections
  --sync-portable     Synchronize core, universe, and testing into portable repo and re-index
  SECTION/PKG...      Explicit package origins to rebuild (e.g. core/kmod universe/mc)

Options:
  --no-portable       Do not sync rebuilt packages into the portable repository
  -h, --help          Show this help message

Environment variables:
  APORTS_TREE         Path to isolated legacy aports tree (default: /home/main/alpaquita-legacy-build)
  REPODEST            Output repository root (default: /home/main/alpaquita-legacy-repo)
  ABUILD_CONF         Path to abuild.conf profile (default: \$APORTS_TREE/testing/legacy-x86_64/abuild.conf)
  PACKAGER_PRIVKEY    RSA private signing key (default: /home/main/.abuild/main-6a4df669.rsa)
EOF
    exit 1
}

# ------------------------------------------------------------------------------
# Helper: Rebuild a single package directory
# ------------------------------------------------------------------------------
build_pkg() {
    pkg_dir=$1
    if [ ! -f "$pkg_dir/APKBUILD" ]; then
        echo "Error: $pkg_dir is not a valid aport directory" >&2
        return 1
    fi

    # Read package metadata without polluting environment
    pkgname=$(cd "$pkg_dir" && abuild -q pkgname 2>/dev/null || sed -n 's/^pkgname=//p' "$pkg_dir/APKBUILD" | tr -d '"'\''')
    pkgver=$(cd "$pkg_dir" && abuild -q pkgver 2>/dev/null || sed -n 's/^pkgver=//p' "$pkg_dir/APKBUILD" | tr -d '"'\''')
    pkgrel=$(cd "$pkg_dir" && abuild -q pkgrel 2>/dev/null || sed -n 's/^pkgrel=//p' "$pkg_dir/APKBUILD" | tr -d '"'\''')

    echo "==> [$pkgname] Building version $pkgver-r$pkgrel from $pkg_dir"

    # Handle GCC special options if necessary
    if [ "$pkgname" = "gcc" ]; then
        (cd "$pkg_dir" && LANG_ADA=false LANG_D=false LANG_FORTRAN=false \
            LANG_GO=false LANG_OBJC=false LANG_JIT=false abuild -r -X)
    else
        (cd "$pkg_dir" && abuild -r -X)
    fi

    # Prune older builds of this package from the output directory
    section=$(basename "$(dirname "$pkg_dir")")
    target_dir="$REPODEST/$section/$ARCH"
    if [ -d "$target_dir" ]; then
        for old_apk in "$target_dir"/"$pkgname"-[0-9]*.apk; do
            [ -f "$old_apk" ] || continue
            cur_apk="$target_dir/${pkgname}-${pkgver}-r${pkgrel}.apk"
            if [ "$old_apk" != "$cur_apk" ]; then
                echo "--> Pruning obsolete package: $(basename "$old_apk")"
                rm -f "$old_apk"
            fi
        done
    fi
}

# ------------------------------------------------------------------------------
# Helper: Re-index and sign a repository section
# ------------------------------------------------------------------------------
index_section() {
    section_dir=$1
    section_name=$(basename "$(dirname "$section_dir")")
    if [ ! -d "$section_dir" ]; then
        return 0
    fi

    count=$(ls "$section_dir"/*.apk 2>/dev/null | wc -l)
    if [ "$count" -eq 0 ]; then
        return 0
    fi

    echo "==> Indexing $section_name ($count packages)..."
    apk index --description "Alpaquita x86_64-v1 repository ($section_name)" \
        --rewrite-arch "$ARCH" \
        -o "$section_dir/APKINDEX.tar.gz" \
        "$section_dir"/*.apk

    echo "==> Signing $section_name index..."
    abuild-sign -k "$PACKAGER_PRIVKEY" "$section_dir/APKINDEX.tar.gz"
}

# ------------------------------------------------------------------------------
# Helper: Synchronize portable repo
# ------------------------------------------------------------------------------
sync_portable_repo() {
    portable_dir="$REPODEST/portable/$ARCH"
    mkdir -p "$portable_dir"
    echo "==> Synchronizing portable repository ($portable_dir)..."

    # Overlay packages from core and universe into portable, resolving duplicates
    for sec in core universe testing; do
        sec_dir="$REPODEST/$sec/$ARCH"
        [ -d "$sec_dir" ] || continue
        for apk in "$sec_dir"/*.apk; do
            [ -f "$apk" ] || continue
            b=$(basename "$apk")
            pkg=$(echo "$b" | sed -E 's/-[0-9].*//')

            # Remove duplicate with same base name if version differs
            for existing in "$portable_dir"/"$pkg"-[0-9]*.apk; do
                if [ -f "$existing" ] && [ "$(basename "$existing")" != "$b" ]; then
                    rm -f "$existing"
                fi
            done
            cp -u "$apk" "$portable_dir/" 2>/dev/null || cp "$apk" "$portable_dir/"
        done
    done

    index_section "$portable_dir"
}

# ==============================================================================
# Parse arguments
# ==============================================================================
MODE="explicit"
GIT_RANGE="HEAD~1..HEAD"
TARGET_PKGS=""

while [ $# -gt 0 ]; do
    case "$1" in
        --git)
            MODE="git"
            shift
            if [ $# -gt 0 ] && [ "${1#-}" = "$1" ]; then
                GIT_RANGE="$1"
                shift
            fi
            ;;
        --outdated)
            MODE="outdated"
            shift
            ;;
        --index-only)
            MODE="index-only"
            shift
            ;;
        --sync-portable)
            MODE="sync-portable"
            shift
            ;;
        --no-portable)
            SYNC_PORTABLE=0
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            TARGET_PKGS="$TARGET_PKGS $1"
            shift
            ;;
    esac
done

# ==============================================================================
# Main execution
# ==============================================================================

if [ "$MODE" = "index-only" ]; then
    echo "=== Re-indexing repository sections ==="
    for sec in "$REPODEST"/*/"$ARCH"; do
        [ -d "$sec" ] && index_section "$sec"
    done
    echo "Done!"
    exit 0
fi

if [ "$MODE" = "sync-portable" ]; then
    echo "=== Synchronizing and re-indexing portable repository ==="
    sync_portable_repo
    echo "Done!"
    exit 0
fi

PKGS_TO_BUILD=""

if [ "$MODE" = "git" ]; then
    echo "=== Detecting changed APKBUILDs using git diff ($GIT_RANGE) ==="
    cd "$APORTS_TREE"
    changed_dirs=$(git diff --name-only "$GIT_RANGE" | grep '/APKBUILD$' | sed 's|/APKBUILD$||' | sort -u || true)
    if [ -z "$changed_dirs" ]; then
        echo "No APKBUILD changes detected in $GIT_RANGE."
        exit 0
    fi
    for d in $changed_dirs; do
        if [ -d "$APORTS_TREE/$d" ]; then
            PKGS_TO_BUILD="$PKGS_TO_BUILD $APORTS_TREE/$d"
        fi
    done

elif [ "$MODE" = "outdated" ]; then
    echo "=== Scanning for missing / outdated packages in $REPODEST ==="
    # Default closure / core set to verify
    for sec in core universe testing; do
        [ -d "$APORTS_TREE/$sec" ] || continue
        for d in "$APORTS_TREE/$sec"/*; do
            [ -f "$d/APKBUILD" ] || continue
            pname=$(basename "$d")
            pver=$(sed -n 's/^pkgver=//p' "$d/APKBUILD" | head -n 1 | tr -d '"'\''')
            prel=$(sed -n 's/^pkgrel=//p' "$d/APKBUILD" | head -n 1 | tr -d '"'\''')
            expected="$REPODEST/$sec/$ARCH/${pname}-${pver}-r${prel}.apk"
            if [ ! -f "$expected" ]; then
                # Check if an older version exists (needs upgrade)
                if ls "$REPODEST/$sec/$ARCH/${pname}"-[0-9]*.apk >/dev/null 2>&1; then
                    echo "Outdated: $pname (target needs ${pver}-r${prel})"
                    PKGS_TO_BUILD="$PKGS_TO_BUILD $d"
                fi
            fi
        done
    done

elif [ -n "$TARGET_PKGS" ]; then
    for t in $TARGET_PKGS; do
        if [ -d "$t" ]; then
            PKGS_TO_BUILD="$PKGS_TO_BUILD $t"
        elif [ -d "$APORTS_TREE/$t" ]; then
            PKGS_TO_BUILD="$PKGS_TO_BUILD $APORTS_TREE/$t"
        else
            # Search sections
            found=""
            for sec in core universe testing; do
                if [ -d "$APORTS_TREE/$sec/$t" ]; then
                    found="$APORTS_TREE/$sec/$t"
                    break
                fi
            done
            if [ -n "$found" ]; then
                PKGS_TO_BUILD="$PKGS_TO_BUILD $found"
            else
                echo "Error: cannot find APKBUILD for origin '$t'" >&2
                exit 1
            fi
        fi
    done
else
    usage
fi

if [ -z "$PKGS_TO_BUILD" ]; then
    echo "No packages queued for build."
    if [ -n "${GITHUB_OUTPUT:-}" ]; then
        echo "packages_changed=false" >> "$GITHUB_OUTPUT"
    fi
    exit 0
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
    echo "packages_changed=true" >> "$GITHUB_OUTPUT"
fi

echo "Packages to build:"
for p in $PKGS_TO_BUILD; do
    echo "  - $(basename "$(dirname "$p")")/$(basename "$p")"
done
echo ""

# Build each package
SECTIONS_MODIFIED=""
for p in $PKGS_TO_BUILD; do
    build_pkg "$p"
    sec_name=$(basename "$(dirname "$p")")
    case " $SECTIONS_MODIFIED " in
        *" $sec_name "*) ;;
        *) SECTIONS_MODIFIED="$SECTIONS_MODIFIED $sec_name" ;;
    esac
done

# Re-index only modified sections
echo "=== Updating repository indexes ==="
for sec in $SECTIONS_MODIFIED; do
    sec_path="$REPODEST/$sec/$ARCH"
    index_section "$sec_path"
done

# Update portable repository if enabled
if [ "$SYNC_PORTABLE" = "1" ]; then
    sync_portable_repo
fi

echo ""
echo "=== Repository update completed successfully! ==="
