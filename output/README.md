<div align="center">

# golangci-lint

> Fork of [dariogriffo/golangci-lint-debian](https://github.com/dariogriffo/golangci-lint-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Fast linters runner for Go.**

![GitHub Release](https://img.shields.io/github/v/release/golangci/golangci-lint?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/golangci/golangci-lint)

</div>

## About

golangci-lint runs dozens of Go linters (staticcheck, govet, errcheck,
gosec, revive and many more) in parallel over a Go module, with caching, a
single `.golangci.yml` configuration file and one combined report. It also
formats code (`golangci-lint fmt`) and integrates with editors and CI.

Inside a Go module:

```sh
golangci-lint run ./...
golangci-lint fmt
golangci-lint linters        # what is enabled
```

**You need Go installed.** golangci-lint calls the `go` command to load
packages, so `go` must be on your `PATH`, at least the Go version your
`go.mod` declares. Any Go works: `sudo apt install golang-go`, or a
toolchain from https://go.dev/dl/. The package only suggests `golang-go`,
so a newer Go installed outside apt is not shadowed by an older one.

**[Read the documentation](https://golangci-lint.run/)**
