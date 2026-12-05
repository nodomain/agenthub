FROM debian:13-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git openssh-client util-linux xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 10001 --shell /bin/bash agenthub
COPY versions.env /build/versions.env
COPY scripts/ /build/scripts/
COPY config/ /build/config/
RUN bash /build/scripts/install-tools.sh && rm -rf /build

ENV HOME=/home/agenthub AGENTHUB_BIND=0.0.0.0
WORKDIR /home/agenthub
EXPOSE 3000
ENTRYPOINT ["/opt/agenthub/start.sh"]
