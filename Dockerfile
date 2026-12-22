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

COPY --from=build /usr/share/nginx/html /usr/share/nginx/html
