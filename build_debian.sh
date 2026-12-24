golangci_lint_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

SUPPORTED="amd64, arm64, armel, armhf, i386, loong64, ppc64el, riscv64, s390x"

if [ -z "$golangci_lint_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <golangci_lint_version> <build_version> [architecture]"
    echo "Example: $0 2.16.0 1 arm64"
    echo "Example: $0 2.16.0 1 all    # Build for all architectures"
    echo "Supported architectures: $SUPPORTED, all"
    exit 1
fi

# Debian architecture -> upstream's .deb asset name. Upstream spells i386 as
# 386 and ppc64el as ppc64le; its armv7 build (GOARM=7) is armhf and its
# armv6 build (GOARM=6) serves armel, as in lazygit and kubeconform.
get_golangci_lint_release() {
    local arch=$1
    case "$arch" in
        "amd64"|"arm64"|"loong64"|"riscv64"|"s390x")
            echo "golangci-lint-${golangci_lint_VERSION}-linux-${arch}"
            ;;
        "i386")    echo "golangci-lint-${golangci_lint_VERSION}-linux-386" ;;
        "ppc64el") echo "golangci-lint-${golangci_lint_VERSION}-linux-ppc64le" ;;
        "armhf")   echo "golangci-lint-${golangci_lint_VERSION}-linux-armv7" ;;
        "armel")   echo "golangci-lint-${golangci_lint_VERSION}-linux-armv6" ;;
        *)         echo "" ;;
    esac
}

# Every upstream Linux build is a static Go binary (CGO off, measured per
# arch), so the package has no Depends line and runs on every suite.

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local golangci_lint_release

    golangci_lint_release=$(get_golangci_lint_release "$build_arch")
    if [ -z "$golangci_lint_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: $SUPPORTED"
        return 1
    fi

    echo "Building for architecture: $build_arch using $golangci_lint_release"

    # Clean up any previous builds for this architecture
    rm -rf "$golangci_lint_release" || true
    rm -f "${golangci_lint_release}.deb" || true

    # Download upstream's .deb for this architecture
    if ! wget -q "https://github.com/golangci/golangci-lint/releases/download/v${golangci_lint_VERSION}/${golangci_lint_release}.deb"; then
        echo "❌ Failed to download golangci-lint .deb for $build_arch"
        return 1
    fi

    # Unpack only the payload; the control data is replaced by ours
    if ! dpkg-deb -x "${golangci_lint_release}.deb" "$golangci_lint_release"; then
        echo "❌ Failed to extract golangci-lint .deb for $build_arch"
        return 1
    fi

    rm -f "${golangci_lint_release}.deb"

    if [ ! -f "$golangci_lint_release/usr/bin/golangci-lint" ]; then
        echo "❌ Unexpected package layout: $golangci_lint_release/usr/bin/golangci-lint not found"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$golangci_lint_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "golangci-lint-$build_arch" \
        --build-arg golangci_lint_VERSION="$golangci_lint_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg GOLANGCI_LINT_RELEASE="$golangci_lint_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "golangci-lint-$build_arch")"
    if ! docker cp "$id:/golangci-lint_$FULL_VERSION.deb" - > "./golangci-lint_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./golangci-lint_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$golangci_lint_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building golangci-lint $golangci_lint_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux arch upstream publishes a .deb for that the mirror carries
    # (upstream's mips64/mips64le builds have no suite here).
    ARCHITECTURES=("amd64" "arm64" "armel" "armhf" "i386" "loong64" "ppc64el" "riscv64" "s390x")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la golangci-lint_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
