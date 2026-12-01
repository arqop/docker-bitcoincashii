FROM debian:bookworm-slim
ARG DEBIAN_FRONTEND=noninteractive
ARG UPSTREAM_COMMIT=a1668c6ab9626156d9b4d3e38e92363f354e8e5a
ARG JOBS=2
LABEL org.opencontainers.image.title="Bitcoin Cash II Core"
LABEL org.opencontainers.image.description="Bitcoin Cash II daemon built from official upstream v27.0.2"
LABEL org.opencontainers.image.source="https://github.com/arqop/docker-bitcoincashii"
LABEL org.opencontainers.image.documentation="https://github.com/BitcoincashII/bitcoincashII-core"
RUN apt-get update && apt-get install -y --no-install-recommends automake autoconf autotools-dev bsdmainutils build-essential ca-certificates cmake curl git libboost-dev libevent-dev libsqlite3-dev libtool pkg-config python3 bison patch && rm -rf /var/lib/apt/lists/*
WORKDIR /usr/src/bitcoincashII-core
RUN git clone --no-checkout https://github.com/BitcoincashII/bitcoincashII-core.git . \
 && git checkout --detach "${UPSTREAM_COMMIT}" \
 && test "$(git rev-parse HEAD)" = "${UPSTREAM_COMMIT}" \
 && make -C depends NO_BOOST=1 NO_LIBEVENT=1 NO_QT=1 NO_SQLITE=1 NO_NATPMP=1 NO_UPNP=1 NO_ZMQ=1 NO_USDT=1 -j"${JOBS}" \
 && BDB_PREFIX="${PWD}/depends/x86_64-pc-linux-gnu" \
 && ./autogen.sh \
 && ./configure --prefix=/usr/local --with-gui=no BDB_LIBS="-L${BDB_PREFIX}/lib -ldb_cxx-4.8" BDB_CFLAGS="-I${BDB_PREFIX}/include" \
 && make -j"${JOBS}" \
 && make install
RUN groupadd --system --gid 10001 bitcoincashii && useradd --system --uid 10001 --gid bitcoincashii --home-dir /var/lib/bitcoincashii --create-home --shell /usr/sbin/nologin bitcoincashii
ENV HOME=/var/lib/bitcoincashii
WORKDIR /var/lib/bitcoincashii
VOLUME ["/var/lib/bitcoincashii/.bitcoincashII"]
EXPOSE 8339 8338
USER bitcoincashii
ENTRYPOINT ["bitcoincashIId"]
CMD ["-printtoconsole"]
