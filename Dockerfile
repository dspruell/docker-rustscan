# syntax=docker/dockerfile:1

# RustScan release to package. This is the single source of truth for the
# image version: the build workflow reads it to tag the image, and the
# check-upstream workflow bumps it when bee-san/RustScan publishes a release.
ARG RUSTSCAN_VERSION=2.4.1

FROM rust:1.100-alpine3.24 AS build
ARG RUSTSCAN_VERSION
RUN apk add --no-cache musl-dev
# Build from crates.io using upstream's Cargo.lock; produces a static musl binary.
RUN cargo install --locked --version "${RUSTSCAN_VERSION}" --root /out rustscan \
    && /out/bin/rustscan --version

FROM alpine:3.24
ARG RUSTSCAN_VERSION
# nmap-scripts and nmap-nselibs are needed for -sC / --script / -sV.
RUN apk add --no-cache \
        ca-certificates \
        nmap \
        nmap-nselibs \
        nmap-scripts \
        tini
COPY --from=build /out/bin/rustscan /usr/local/bin/rustscan

LABEL org.opencontainers.image.title="rustscan" \
      org.opencontainers.image.description="RustScan port scanner with Nmap, on Alpine" \
      org.opencontainers.image.version="${RUSTSCAN_VERSION}" \
      org.opencontainers.image.licenses="GPL-3.0-only"

# Runs as root on purpose: Nmap SYN scans (-sS) and OS detection (-O) need raw sockets.
ENTRYPOINT ["/sbin/tini", "--", "rustscan"]
CMD ["--help"]
