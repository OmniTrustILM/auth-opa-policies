# Add build args to allow easy version updates
ARG NGINX_BUILD_IMAGE=nginx:1.29.2-alpine
ARG NGINX_RUN_IMAGE=nginx/nginx-unprivileged:1.30.8-alpine
ARG OPA_IMAGE=openpolicyagent/opa:1.10.0-static@sha256:32f1544858be83d51ba15838ba0fca19235e260a4fb46b52fe3c977f6a131e40

FROM ${OPA_IMAGE} AS opa

FROM ${NGINX_BUILD_IMAGE} AS build

COPY --from=opa /opa /usr/local/bin/opa
COPY ./policies /usr/share/nginx/html/bundles/policies

WORKDIR /usr/share/nginx/html/bundles

RUN opa build -b policies && rm -r policies

# package to rootless image
FROM ${NGINX_RUN_IMAGE}

LABEL org.opencontainers.image.authors="ILM <ilm@omnitrust.com>"

# Patch base-image OS packages that the org Trivy gate flags (busybox CVE-2026-38753, CVE-2026-38755,
# CVE-2026-124747, CVE-2025-60876). The pinned minimum makes the build fail fast if the fixed package is
# missing, and raising it changes this layer, so the build cache cannot serve the old package.
USER root
RUN apk add --no-cache --upgrade "busybox>=1.37.0-r35" "busybox-binsh>=1.37.0-r35"
USER 101

COPY --from=build /usr/share/nginx/html /usr/share/nginx/html
