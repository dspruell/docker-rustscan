# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Unofficial container image for [RustScan](https://github.com/bee-san/RustScan) with Nmap bundled, published to `ghcr.io/dspruell/rustscan` (amd64 only). This repo only packages RustScan; it is not a fork.

## Commands

```sh
docker build -t rustscan .                                  # build
docker run --rm rustscan --version                          # quick check
docker run --rm --entrypoint nmap rustscan --version
```

## How it fits together

- `Dockerfile`: two stages. A `rust:*-alpine` builder runs `cargo install --locked rustscan` from **crates.io** (not upstream release assets, whose names change between releases), and the binary is copied into `alpine` with `nmap`, `nmap-scripts`, `nmap-nselibs` and `tini`. Runs as root on purpose, for Nmap raw sockets.
- **`ARG RUSTSCAN_VERSION` in the `Dockerfile` is the single source of truth for the version.** `build.yml` parses it with `sed` to produce the semver tags, and `check-upstream.yml` rewrites it. Keep the line in the form `ARG RUSTSCAN_VERSION=X.Y.Z` at the start of the line.
- `.github/workflows/build.yml`: builds, smoke-tests (version checks plus an nmap run), then pushes to GHCR. Runs on pushes to `main` (PRs build and test only) and weekly to pick up base-image security fixes.
- `.github/workflows/check-upstream.yml`: daily. Compares the latest `bee-san/RustScan` release against the ARG, waits until that version is on crates.io, then opens a bump PR. Uses the `UPSTREAM_PR_TOKEN` secret (a PAT) so the PR triggers CI, and falls back to `GITHUB_TOKEN`.
- `.github/dependabot.yml`: bumps base images and the GitHub Actions versions. Actions are pinned by commit SHA with a version comment.
