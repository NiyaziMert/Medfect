# Build stage
FROM golang:1.22-alpine AS builder

WORKDIR /app

# Copy dependency files
COPY go.mod ./
# Add gin dependency cache
RUN go mod download

# Copy source code
COPY main.go ./

# Build statically-linked binary
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o medflow-backend main.go

# Production stage
FROM alpine:3.19

RUN apk --no-cache add ca-certificates tzdata

WORKDIR /app/

# Copy binary from builder
COPY --from=builder /app/medflow-backend .

# Run as non-root user for HIPAA security hardening
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

EXPOSE 8080

ENV GIN_MODE=release

CMD ["./medflow-backend"]
