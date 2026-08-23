# ---------------------------------------------------------------------------
# Dockerfile for the DeployDemo DMVCFramework server.
#
# Delphi cross-compiles the Linux64 ELF binary on Windows (PAServer/SDK),
# so this image just packages the already-built executable into a small
# Debian runtime. Build the Linux64 target first:
#
#   msbuild DeployDemo.dproj /t:Build /p:Config=Release /p:Platform=Linux64
#
# then copy the resulting binary next to this Dockerfile as "DeployDemo".
# ---------------------------------------------------------------------------
FROM debian:bookworm-slim

# DMVCFramework on Linux needs the C/C++ runtime that the Delphi RTL links
# against. ca-certificates is handy when the app makes outbound HTTPS calls.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libc6 \
        ca-certificates \
        curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# The cross-compiled ELF binary and its dotEnv profile.
COPY DeployDemo /app/DeployDemo
COPY .env.prod /app/.env.prod

RUN chmod +x /app/DeployDemo

# The server listens on 8123 (see the dotEnv default in DeployDemo.dpr).
EXPOSE 8123

# A container-native health probe: the orchestrator polls /health.
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
    CMD curl -fsS http://localhost:8123/health || exit 1

ENTRYPOINT ["/app/DeployDemo"]
