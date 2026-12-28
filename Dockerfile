# syntax=docker/dockerfile:1

FROM oven/bun:1.4-slim AS build
WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY . .
RUN bun run build:web

FROM oven/bun:1.4-slim AS runtime
WORKDIR /app

RUN groupadd --system --gid 1001 harness \
 && useradd --system --uid 1001 --gid harness --create-home harness \
 && mkdir -p /data \
 && chown harness:harness /data

ENV NODE_ENV=production \
    HOME=/home/harness \
    HARNESS_PORT=8787 \
    HARNESS_HOME=/data \
    HARNESS_WEB_DIST=/app/dist/web

COPY --from=build --chown=harness:harness /app/package.json ./package.json
COPY --from=build --chown=harness:harness /app/node_modules ./node_modules
COPY --from=build --chown=harness:harness /app/src ./src
COPY --from=build --chown=harness:harness /app/dist ./dist

USER harness

VOLUME ["/data"]
EXPOSE 8787

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD bun -e "fetch('http://127.0.0.1:' + (process.env.HARNESS_PORT || 8787) + '/health').then((r) => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["bun", "src/server/main.ts"]
