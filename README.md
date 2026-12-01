# Bitcoin Cash II Core image

This repository independently builds a container image from the official
[Bitcoin Cash II Core upstream](https://github.com/BitcoincashII/bitcoincashII-core).
The first image release is based on upstream **v27.0.2**, commit
`a1668c6ab9626156d9b4d3e38e92363f354e8e5a`.

The source fork is maintained separately as `arqop/bitcoincashII-core`; this
build repository does not copy or depend on another personal fork. Image tags
will be published as `ghcr.io/arqop/bitcoincashii:<version>` when the matching
`v<version>` tag is pushed here.

## Build locally

From this directory, on an x86_64 Linux host with Docker BuildKit:

```sh
docker build --build-arg UPSTREAM_COMMIT=a1668c6ab9626156d9b4d3e38e92363f354e8e5a \
  -t bitcoincashii:v27.0.2 .
```

The Dockerfile builds the legacy wallet against Berkeley DB 4.8, following the
upstream v27.0.2 Unix build guide, to retain compatibility with existing legacy
wallets. It runs as an unprivileged user, stores data at
`/var/lib/bitcoincashii`, and expects persistent storage and deployment
configuration to be supplied by the host's Compose setup. P2P ports 8339
(mainnet) and 8338 (testnet) are exposed; RPC is not published by the image.

This repo defines the image build and publish workflow only. It does not change
an existing node's data, perform a reindex/resync, or manage deployment Compose.

## Compose example

Copy `bitcoin.conf.example` to `bitcoin.conf`, create `data/`, and make the
data directory writable by the image's fixed UID (10001) before starting:

```sh
cp bitcoin.conf.example bitcoin.conf
mkdir -p data
sudo chown 10001:10001 data
docker compose up -d
```

The sample Compose file publishes only mainnet P2P. RPC stays bound to loopback
inside the container; the healthcheck uses the local cookie-authenticated CLI.
No custom startup script or generated RPC credentials are required.
