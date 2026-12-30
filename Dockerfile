# Apple rejects devices provisioned with the Android CoreADI library that this repo's
# D server uses (401 on finishMachineProvisioning), so run anisette-server-rs with the
# macOS library instead. Pinned to the image built from commit 7a480dc.
FROM ghcr.io/fdkevin0/anisette-server-rs@sha256:e55a5e75c6f989f2ba8c04d8154eaad7cacc909a6878b44a963affdfc1337727

ENV ANISETTE_BACKEND=macos \
    ANISETTE_V3_ONLY=true \
    ANISETTE_LISTEN=0.0.0.0:6969

EXPOSE 6969
