# Jedi Academy jaPRO dedicated server: jaPRO (videoP/jaPRO, TaystJK/OpenJK based) built from source, x86_64.
# No game data is included.
ARG JAPRO_REF=main

FROM ubuntu:24.04 AS build
ARG JAPRO_REF
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates git build-essential cmake zlib1g-dev && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${JAPRO_REF}" https://github.com/videoP/jaPRO.git /src && \
    git -C /src rev-parse HEAD > /src.commit
WORKDIR /src/build
RUN cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/out \
      -DBuildMPDed=ON -DBuildMPGame=ON \
      -DBuildMPEngine=OFF -DBuildMPCGame=OFF -DBuildMPUI=OFF -DBuildMPRdVanilla=OFF -DBuildMPRend2=OFF -DBuildMPRdVulkan=OFF && \
    cmake --build . -j"$(nproc)" && cmake --install . && cp /src.commit /out/ && find /out -type f | sort

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Jedi Academy jaPRO server" \
      org.opencontainers.image.source="https://github.com/danpowell88/japro-server" \
      org.opencontainers.image.licenses="GPL-2.0-only"
RUN apt-get update && apt-get install -y --no-install-recommends zlib1g libstdc++6 && rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /ja -s /usr/sbin/nologin ja
COPY --from=build /out /opt/japro
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=29070 \
    HOSTNAME="jaPRO" \
    MAXCLIENTS=16 \
    EXTRA_ARGS=""
# /ja: home path (configs, logs, accounts database) - persisted. /gamedata/base: read-only retail base (assets0-3.pk3).
VOLUME ["/ja"]
USER ja
EXPOSE 29070/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
