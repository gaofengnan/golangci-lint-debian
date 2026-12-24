![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/golangci-lint-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/golangci-lint-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/golangci-lint-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/golangci-lint-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/golangci-lint-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>golangci-lint for Debian
   </p>
</h1>
<p align="center">
 Fast linters runner for Go.
</p>

# golangci-lint for Debian

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [golangci-lint](https://github.com/golangci/golangci-lint/) hosted at
[deb.griffo.io](https://deb.griffo.io)

**The package and the command are both `golangci-lint`**, the same name as
upstream's own `.deb`. Neither Debian nor Ubuntu ships golangci-lint, so
there is no archive package to replace. Our `<version>-1~griffo` sorts above
upstream's bare `<version>`, so an install of upstream's `.deb` upgrades in
place.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures (every Linux build upstream publishes that the mirror
carries; upstream's mips64/mips64le builds have no suite here):
- amd64 (x86_64), arm64 (aarch64), armhf (32-bit ARM, hard float; upstream's armv7 build)
- armel (32-bit ARM, soft float; upstream's armv6 build), i386 (32-bit x86)
- ppc64el, s390x, riscv64, loong64

Every architecture is a static Go binary with no library dependencies, so all
of them run on every suite. Which architectures each suite actually carries
is up to the distribution (e.g. Ubuntu has no armel, loong64 or i386 packages
on the mirror).

One package per architecture is built and shared by every suite
(`golangci-lint_<version>-<build>~griffo_<arch>.deb`). It repackages
upstream's own `.deb`: the binary is shipped unchanged, with our own control
data.

### You need Go installed

golangci-lint is a runner: it calls the `go` command (`go env`, `go list`) to
load the packages it lints, so a Go toolchain must be on your `PATH`. Without
one it stops with `go command required, not found`. Any Go install works,
from apt or from [go.dev](https://go.dev/dl/), as long as it is at least the
Go version your module declares in `go.mod`.

The package only **suggests** `golang-go`, it doesn't depend on or recommend
it. Many Go developers run a newer toolchain from go.dev in `/usr/local/go`,
and a distro `golang-go` pulled in by apt would put an older `/usr/bin/go`
ahead of it on a typical `PATH`. If you want the distribution's Go:

```sh
sudo apt install golang-go
```

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the golangci-lint source code, see
[golangci-lint](https://github.com/golangci/golangci-lint/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-golangci-lint-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-golangci-lint-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/golangci-lint-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y golangci-lint
```

Then, inside a Go module:

```sh
golangci-lint run ./...
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/golangci-lint-debian/releases) page.
2. Install it with apt.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <golangci_lint_version> <build_version> <architecture>
# Example: ./build.sh 2.16.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <golangci_lint_version> <build_version> all
# Example: ./build.sh 2.16.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armel, armhf, i386, loong64, ppc64el, riscv64, s390x)

## Disclaimer

- This repo is not open for issues related to golangci-lint. This repo is only for _unofficial_ Debian packaging.
