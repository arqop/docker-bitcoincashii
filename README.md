# Bitcoin Cash II Core image

[![Image build](https://github.com/arqop/docker-bitcoincashii/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-bitcoincashii/actions/workflows/publish.yml)

This repository packages the official Bitcoin Cash II Core Linux release in a
small runtime image. It does not compile or modify the daemon. The initial
image uses the upstream v27.0.2 x86_64 release archive and verifies its
SHA-256 digest
(d41465503f0322b2ab93e6f74621d08365d52f41136811c8cf39aeeb4866259f)
during the image build.

- Upstream project: https://github.com/BitcoincashII/bitcoincashII-core
- Release archive: bitcoincashII-27.0.2-linux64.tar.gz
- Source fork: https://github.com/arqop/bitcoincashII-core
- Image: ghcr.io/arqop/bitcoincashii:v27.0.2

The release contains bitcoincashIId, bitcoincashII-cli,
bitcoincashII-wallet, bitcoincashII-tx, and bitcoincashII-util.
The image runs as UID/GID 10001 with home /home/bitcoincashii and uses the upstream daemon directly; it has
no custom startup script. Runtime configuration is supplied as the daemon's
normal bitcoincashII.conf file.

## Compose example

Copy bitcoin.conf.example to bitcoin.conf, create data/ and rpc-cookie/, and make both
directories writable by the image user (UID/GID 10001) before starting:

```sh
cp bitcoin.conf.example bitcoin.conf
mkdir -p data rpc-cookie
sudo chown -R 10001:10001 data rpc-cookie
chmod 644 bitcoin.conf
docker compose up -d
```

The sample Compose file publishes only mainnet P2P. The config explicitly binds
IPv4 because the daemon's default IPv6 listener is v6-only in this image; RPC
stays bound to loopback inside the container; the healthcheck uses the cookie mounted at /run/bitcoincashii-rpc. The RPC cookie directory must remain private; mount it read-only into any RPC client container.
No static RPC password or generated configuration is needed.

## Build locally

On an x86_64 Linux host with Docker BuildKit:

```sh
docker build \
  --build-arg UPSTREAM_VERSION=27.0.2 \
  --build-arg UPSTREAM_ARCHIVE_SHA256=d41465503f0322b2ab93e6f74621d08365d52f41136811c8cf39aeeb4866259f \
  -t bitcoincashii:v27.0.2 .
```

Pushing a matching v<version> tag to this repo publishes the image to GHCR.

The sample config includes the bootstrap peers currently configured on Elias.
Remove or update those addnode entries if the upstream network's peer set
changes.
