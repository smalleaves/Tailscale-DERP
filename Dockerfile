# ---- 构建阶段 ----
FROM golang:1.27-alpine AS builder

WORKDIR /app
RUN apk add --no-cache git

# 接收外部传入的版本号，默认值为 latest
ARG TS_VERSION=latest
RUN if ! echo "${TS_VERSION}" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then \
      echo "Invalid Tailscale version: ${TS_VERSION}" >&2; \
      exit 1; \
    fi && go install tailscale.com/cmd/derper@${TS_VERSION}

# ---- 运行阶段 ----
FROM alpine:3.20

RUN apk add --no-cache ca-certificates
COPY --from=builder /go/bin/derper /usr/local/bin/derper

ENTRYPOINT ["/usr/local/bin/derper"]
