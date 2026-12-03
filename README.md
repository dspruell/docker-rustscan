# docker-rustscan

Unofficial container image for the [RustScan](https://github.com/bee-san/RustScan) network scanner, built on Alpine Linux with Nmap (including NSE scripts) bundled.

```
ghcr.io/dspruell/rustscan
```

## Usage

```sh
docker run --rm --network host --ulimit nofile=65535:65535 \
  ghcr.io/dspruell/rustscan -a 192.0.2.10 -- -sV -sC
```

- Arguments after `--` are passed to Nmap.
- `--ulimit nofile=...` lets RustScan use a large batch size; without it, scans are slower.
- `--network host` scans from the host's network stack. It's optional, but without it scans originate from the Docker bridge network.
- The container runs as root so Nmap raw-socket scans (`-sS`, `-O`) work.

To run Nmap directly:

```sh
docker run --rm --network host --entrypoint nmap ghcr.io/dspruell/rustscan -sS 192.0.2.10
```

## Tags

| Tag | Meaning |
| --- | --- |
| `2.4.1`, `2.4`, `2` | RustScan version |
| `latest` | Latest build from `main` |
| `sha-<commit>` | Build of a specific commit in this repo |

Images are rebuilt weekly to pick up Alpine and Nmap security updates, so version tags move to newer builds of the same RustScan release.

## Building locally

```sh
docker build -t rustscan .
docker build --build-arg RUSTSCAN_VERSION=2.4.1 -t rustscan .   # specific release
```

## Updates

- **RustScan:** the `check-upstream` workflow checks daily for a new upstream release and opens a PR that bumps `ARG RUSTSCAN_VERSION` in the `Dockerfile`. Merging the PR publishes the new image.
- **Base images and Actions:** Dependabot opens weekly grouped PRs.

For the bump PRs to trigger CI, add a repository secret `UPSTREAM_PR_TOKEN`: a fine-grained personal access token scoped to this repo with **Contents** and **Pull requests** read/write.
