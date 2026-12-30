FROM node:24-bookworm-slim
ARG PINE_VERSION
LABEL org.opencontainers.image.source="https://github.com/danls/pine-unraid" \
      org.opencontainers.image.version="${PINE_VERSION}"
RUN apt-get update && apt-get install -y --no-install-recommends \
    tini git ca-certificates bubblewrap procps curl python3 fonts-liberation fonts-noto-color-emoji \
    libasound2 libatk-bridge2.0-0 libatk1.0-0 libatspi2.0-0 libcairo2 libcups2 libdbus-1-3 \
    libdrm2 libgbm1 libglib2.0-0 libnspr4 libnss3 libpango-1.0-0 libx11-6 libxcb1 \
    libxcomposite1 libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2 libxshmfence1 \
    && rm -rf /var/lib/apt/lists/*
RUN test -n "$PINE_VERSION" && npm install -g --no-audit --no-fund "@pmndre/pine@$PINE_VERSION" && npm cache clean --force
RUN apt-get update && apt-get install -y --no-install-recommends openssh-server \
    && rm -f /etc/ssh/ssh_host_* && rm -rf /var/lib/apt/lists/*
COPY --chmod=755 entrypoint.sh /usr/local/bin/start-container
WORKDIR /root
HEALTHCHECK --start-period=180s --interval=30s --timeout=5s CMD curl -fsS http://127.0.0.1:7463/health || exit 1
ENTRYPOINT ["/usr/bin/tini","--","start-container"]
