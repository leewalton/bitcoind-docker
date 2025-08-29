# MIT License
# Copyright (c) 2025 Lee Walton
# See LICENSE file for details

# ---------- Build Stage ----------
FROM alpine:3.18 AS build
WORKDIR /build

# Install tools
RUN apk update && \
    apk add --no-cache wget ca-certificates tar gzip xz bzip2 gnupg && \
    update-ca-certificates

# Accept Bitcoin version as build arg
ARG BITCOIN_VERSION=28.1

# Download tarball, checksums, and Bitcoin Core GPG keys
RUN wget -q https://bitcoin.org/bin/bitcoin-core-${BITCOIN_VERSION}/bitcoin-${BITCOIN_VERSION}-x86_64-linux-gnu.tar.gz

# Extract bitcoind binary
RUN tar -zxf bitcoin-${BITCOIN_VERSION}-x86_64-linux-gnu.tar.gz

# ---------- Runtime Stage ----------
FROM debian:bookworm-slim

# Install runtime dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        libstdc++6 \
        tar gzip \
    && rm -rf /var/lib/apt/lists/*

# Create unprivileged user
RUN addgroup --system bitcoind && \
    adduser --system --ingroup bitcoind --home /home/bitcoind --shell /bin/sh bitcoind

# Copy bitcoind from build stage
ARG BITCOIN_VERSION=28.1
COPY --from=build /build/bitcoin-${BITCOIN_VERSION}/bin/bitcoind /usr/local/bin/bitcoind
RUN chown bitcoind:bitcoind /usr/local/bin/bitcoind

# Switch to unprivileged user
USER bitcoind
WORKDIR /home/bitcoind

# Persistent blockchain data
VOLUME ["/home/bitcoind/.bitcoin"]

# Entrypoint and default command
ENTRYPOINT ["bitcoind"]
CMD ["-printtoconsole", "-server=1", "-txindex=1"]
