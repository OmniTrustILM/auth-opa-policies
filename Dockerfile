# Add build args to allow easy version updates
ARG NGINX_BUILD_IMAGE=nginx:1.31.11-alpine
ARG NGINX_RUN_IMAGE=nginx/nginx-unprivileged:1.31.11-alpine
ARG OPA_IMAGE=openpolicyagent/opa:1.23.3-static@sha256:897ef5d4b6620fdefbf24cc2bcb82d1fddc66d0f89235f4ca723710b722323a2

FROM ${OPA_IMAGE} AS opa

FROM ${NGINX_BUILD_IMAGE} AS build

COPY --from=opa /opa /usr/local/bin/opa
COPY ./policies /usr/share/nginx/html/bundles/policies

WORKDIR /usr/share/nginx/html/bundles

RUN opa build -b policies && rm -r policies

# package to rootless image
FROM ${NGINX_RUN_IMAGE}

LABEL org.opencontainers.image.authors="ILM <ilm@omnitrust.com>"

# Patch base-image packages that the org Trivy gate flags as HIGH:
#   busybox, busybox-binsh, ssl_client - CVE-2026-38754, CVE-2026-124747, CVE-2026-140044.
# The pinned minimums make the build fail fast if a fixed package ever goes missing.
# Raising one also changes this layer, so the build cache cannot serve the old packages.
USER root
RUN apk add --no-cache --upgrade "busybox-binsh>=1.37.0-r35" "busybox>=1.37.0-r35" "ssl_client>=1.37.0-r35"
USER 101

COPY --from=build /usr/share/nginx/html /usr/share/nginx/html
