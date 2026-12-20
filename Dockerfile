# syntax=docker/dockerfile:1
# Debian (glibc) base: leveldown, a pouchdb dependency, ships prebuilt binaries for it,
# so nothing is compiled. To update the base, resolve the new digest with
# `docker buildx imagetools inspect node:22-bookworm-slim`.
ARG NODE_IMAGE=node:22-bookworm-slim@sha256:c88745c2d38bc82ba20d2bdfdb18423b1d2b8968dbcfc6dbae140044ed14b31e

FROM ${NODE_IMAGE} AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund

FROM ${NODE_IMAGE}
ARG VERSION=dev
LABEL org.opencontainers.image.title="obsidian-livesync-headless" \
      org.opencontainers.image.description="Bidirectional Obsidian LiveSync for headless servers" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${VERSION}"
ENV NODE_ENV=production
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY package.json ./
COPY src ./src
# config.json is mounted at /app/config.json; keep the state on a volume with
# "statePath": "/data/sync-state.json" and the vault at the configured vaultPath.
USER 10000:10000
ENTRYPOINT ["node", "src/sync.mjs"]
CMD ["--daemon"]
