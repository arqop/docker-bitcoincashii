FROM ubuntu:24.04
ARG UPSTREAM_VERSION=27.0.2
ARG UPSTREAM_ARCHIVE_SHA256=d41465503f0322b2ab93e6f74621d08365d52f41136811c8cf39aeeb4866259f
LABEL org.opencontainers.image.title="Bitcoin Cash II Core"
LABEL org.opencontainers.image.description="Official Bitcoin Cash II v27.0.2 Linux binaries in a container"
LABEL org.opencontainers.image.source="https://github.com/arqop/docker-bitcoincashii"
LABEL org.opencontainers.image.documentation="https://github.com/BitcoincashII/bitcoincashII-core"
LABEL org.opencontainers.image.version="${UPSTREAM_VERSION}"
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl passwd libevent-2.1-7t64 libevent-pthreads-2.1-7t64 libminiupnpc17 libnatpmp1t64 libsqlite3-0 libzmq5 && rm -rf /var/lib/apt/lists/*
RUN set -eux; \
    archive="bitcoincashII-${UPSTREAM_VERSION}-linux64.tar.gz"; \
    url="https://github.com/BitcoincashII/bitcoincashII-core/releases/download/v${UPSTREAM_VERSION}/${archive}"; \
    curl -fL "${url}" -o "/tmp/${archive}"; \
    echo "${UPSTREAM_ARCHIVE_SHA256}  /tmp/${archive}" | sha256sum -c -; \
    tar -xzf "/tmp/${archive}" --strip-components=2 -C /usr/local/bin; \
    chmod 0755 /usr/local/bin/bitcoincashII*
RUN groupadd --system --gid 10001 bitcoincashii && useradd --system --uid 10001 --gid bitcoincashii --home-dir /var/lib/bitcoincashii --create-home --shell /usr/sbin/nologin bitcoincashii \
 && mkdir -p /var/lib/bitcoincashii/.bitcoincashII \
 && chown -R bitcoincashii:bitcoincashii /var/lib/bitcoincashii
ENV HOME=/var/lib/bitcoincashii
WORKDIR /var/lib/bitcoincashii
VOLUME ["/var/lib/bitcoincashii/.bitcoincashII"]
EXPOSE 8339 8338
USER 10001:10001
ENTRYPOINT ["bitcoincashIId"]
CMD ["-printtoconsole"]
