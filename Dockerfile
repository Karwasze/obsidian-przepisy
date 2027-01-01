# syntax=docker/dockerfile:1
FROM ubuntu:24.04 AS builder

# Must match `toolchain` in package.blood.
ARG BLOOD_VERSION=0.0.30
# Blood targets recent CPUs unless told otherwise. This runs on any.
ENV BLOOD_CPU=generic

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates clang curl git libc6-dev lld && rm -rf /var/lib/apt/lists/*

ADD --checksum=sha256:aa370ee4ec5204e7c76273840e27af55ca55a72f8171f29de323aae0ad6a2a6e \
    https://raw.githubusercontent.com/anomalyco/blood/v0.0.30/tools/install/install.sh /tmp/install.sh
RUN sh /tmp/install.sh --version "$BLOOD_VERSION"
ENV PATH="/root/.blood/bin:$PATH"

WORKDIR /app
COPY . .
RUN blood test && blood build -o build/vault

FROM ubuntu:24.04

# The backup job uses the sqlite3 command.
RUN apt-get update && apt-get install -y --no-install-recommends sqlite3 tzdata && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/build/vault /usr/local/bin/vault

WORKDIR /database
ENV VAULT_DATABASE=/database/products.db
# Listens on every interface. IP addresses always work, other host names must be listed.
ENV VAULT_HOSTS=""
EXPOSE 4321

CMD ["vault"]
