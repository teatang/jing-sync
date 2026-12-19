# 第一阶段：构建 Node.js 前端（在宿主机原生架构运行，避免多架构 QEMU 模拟耗时）
FROM --platform=$BUILDPLATFORM node:22-alpine AS frontend-builder
ARG APP_VERSION=1.3.1
WORKDIR /app/frontend
COPY frontend/package.json frontend/pnpm-lock.yaml ./
RUN corepack enable && pnpm install --frozen-lockfile
COPY frontend/ ./
RUN VITE_APP_VERSION=${APP_VERSION} pnpm run build

# 第二阶段：构建 Go 后端（包含 SQLite CGO 依赖）
FROM golang:1.24-alpine AS backend-builder
ARG TARGETOS
ARG TARGETARCH
ARG APP_VERSION=1.3.1
ARG GOPROXY=https://proxy.golang.org,direct
WORKDIR /go/src/app
RUN apk add --no-cache gcc musl-dev
ENV GOPROXY=${GOPROXY}
COPY go.mod go.sum ./
RUN go mod download
COPY . .
# 复制前端构建产物到 Go embed 目录 public/web
COPY --from=frontend-builder /app/frontend/dist ./public/web
RUN CGO_ENABLED=1 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH} \
    go build -ldflags="-s -w -X jing-sync/boot/config.AppVersion=${APP_VERSION} -extldflags=-static" \
    -o /go/bin/app ./cmd/main.go

# 第三阶段：生成最终精简镜像
FROM alpine:latest
ARG APP_VERSION=1.3.1
LABEL org.opencontainers.image.title="jing-sync" \
      org.opencontainers.image.description="Full-stack file synchronization & cron scheduling web application" \
      org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.source="https://github.com/teatang/jing-sync"
WORKDIR /app
# 安装运行时依赖：ca-certificates (HTTPS)、tzdata (Cron 时区)、sqlite
RUN apk add --no-cache ca-certificates tzdata sqlite
# 复制后端可执行文件
COPY --from=backend-builder /go/bin/app .

EXPOSE 8888
VOLUME ["/app/data"]
CMD ["./app"]
