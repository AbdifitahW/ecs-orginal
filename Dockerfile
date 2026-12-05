# syntax=docker/dockerfile:1

#####################
### Server Build Step
#####################
FROM --platform=${TARGETPLATFORM:-linux/amd64} golang:1.25-bookworm AS server-builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    libc6-dev \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir /server
WORKDIR /server

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod \
    go mod download

COPY . ./

ARG COMMITHASH
ARG VERSION
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    COMMITHASH=${COMMITHASH} VERSION=${VERSION} GOOS=${TARGETOS} GOARCH=${TARGETARCH} make build-server

#################
### UI Build Step
#################
FROM --platform=${TARGETPLATFORM:-linux/amd64} node:22-bookworm AS ui-builder

WORKDIR /ui

COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci --maxsockets 1

COPY . .
RUN make build-ssr
RUN make build-ui

################
### Runtime Step
################
FROM --platform=${TARGETPLATFORM:-linux/amd64} debian:bookworm-slim

ARG COMMITHASH
ARG VERSION
LABEL org.opencontainers.image.revision=${COMMITHASH} \
      org.opencontainers.image.version=${VERSION} \
      org.opencontainers.image.source="https://github.com/getfider/fider"

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Dedicated non-root user/group; fixed UID/GID so it's stable across rebuilds
# and predictable for volume permissions (e.g. if BLOB_STORAGE=fs is used).
RUN groupadd --gid 10001 fider \
    && useradd --uid 10001 --gid fider --no-create-home --shell /usr/sbin/nologin fider

WORKDIR /app

COPY --from=server-builder --chown=fider:fider /server/migrations /app/migrations
COPY --from=server-builder --chown=fider:fider /server/views /app/views
COPY --from=server-builder --chown=fider:fider /server/locale /app/locale
COPY --from=server-builder --chown=fider:fider /server/LICENSE /app
COPY --from=server-builder --chown=fider:fider /server/fider /app
COPY --from=server-builder --chown=fider:fider /server/static /app/static

COPY --from=ui-builder --chown=fider:fider /ui/favicon.png /app
COPY --from=ui-builder --chown=fider:fider /ui/dist /app/dist
COPY --from=ui-builder --chown=fider:fider /ui/robots.txt /app
COPY --from=ui-builder --chown=fider:fider /ui/ssr.js /app

USER fider

EXPOSE 3000

HEALTHCHECK --timeout=5s CMD ./fider ping

CMD ./fider migrate && ./fider
