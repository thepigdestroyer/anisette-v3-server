# Apple rejects devices provisioned with the Android CoreADI library that this repo's
# D server uses (401 on finishMachineProvisioning), so run anisette-server-rs with the
# macOS library instead.
#
# SideStore sends its device identifier as hex, which the published image rejects, so the
# server is rebuilt from the same commit with this fix applied:
# https://github.com/fdkevin0/anisette-server-rs/pull/33
FROM rust:1.100.1-bookworm AS build
RUN apt-get update && apt-get install -y --no-install-recommends cmake clang libclang-dev ninja-build \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git init -q \
    && git fetch -q --depth 1 https://github.com/fdkevin0/anisette-server-rs.git 7a480dc797c33cfe73706e55f76b84015855e02b \
    && git checkout -q FETCH_HEAD
COPY patches/hex-identifier.patch /tmp/hex-identifier.patch
RUN git apply /tmp/hex-identifier.patch \
    && cargo build --locked --release -p anisette-server --bin anisette-server

FROM ghcr.io/fdkevin0/anisette-server-rs@sha256:e55a5e75c6f989f2ba8c04d8154eaad7cacc909a6878b44a963affdfc1337727
COPY --from=build /src/target/release/anisette-server /usr/local/bin/anisette-server

ENV ANISETTE_BACKEND=macos \
    ANISETTE_V3_ONLY=true \
    ANISETTE_LISTEN=0.0.0.0:6969

RUN anisette-server --backend macos --check

EXPOSE 6969
