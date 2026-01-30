FROM golang:1.25-alpine AS builder
WORKDIR /app
COPY . .

RUN go mod tidy
RUN go build -o catalog

FROM alpine:latest

WORKDIR /app

COPY --from=builder /app/catalog .

CMD ["./catalog"]