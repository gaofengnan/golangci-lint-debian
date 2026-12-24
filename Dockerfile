FROM debian:bookworm

ARG golangci_lint_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG GOLANGCI_LINT_RELEASE

RUN mkdir -p /output/DEBIAN

# Upstream's .deb, extracted by build_debian.sh: the static binary at the
# path upstream uses. Its doc files are replaced by ours below.
COPY ${GOLANGCI_LINT_RELEASE}/usr/bin/golangci-lint /output/usr/bin/golangci-lint
RUN mkdir -p /output/usr/share/doc/golangci-lint

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/golangci-lint/
COPY output/changelog.Debian /output/usr/share/doc/golangci-lint/
COPY output/README.md /output/usr/share/doc/golangci-lint/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/golangci-lint/changelog.Debian
RUN sed -i "s/golangci_lint_VERSION/$golangci_lint_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Normalise modes: COPY keeps the build host's (a 002 umask makes files group-writable)
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/golangci-lint /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /golangci-lint_${FULL_VERSION}.deb
