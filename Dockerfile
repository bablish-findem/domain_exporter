# ----------------------------
# Stage 1: Build
# ----------------------------
FROM golang:1.22-alpine AS builder

WORKDIR /app
RUN apk add --no-cache git

# Cache deps
COPY go.mod go.sum ./
RUN go mod download

# Copy source
COPY . .

# Build static binary with full permissions
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o /domain_exporter .

# ----------------------------
# Stage 2: Runtime
# ----------------------------
FROM alpine:3.20

WORKDIR /app

# Create non-root user (good practice)
RUN adduser -D -u 10001 exporter

# Copy binary and fix permissions
COPY --from=builder /domain_exporter /domain_exporter
RUN chmod 755 /domain_exporter

# Switch to non-root
USER exporter

EXPOSE 9203

ENTRYPOINT ["/domain_exporter"]
CMD ["--config=/config.yml"]
