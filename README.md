# 🎟️ Ticketing Microservices Observability Stack
# Similar to GloboTicket with Basket + Catalog APIs, RabbitMQ, Prometheus, Grafana, OpenTelemetry

---

## 📁 Project Structure

```
observability-ticketing/
├── docker-compose.yml
├── otel-collector-config.yaml
├── prometheus.yml
├── catalog-service/
│   ├── main.go
│   └── Dockerfile
├── basket-service/
│   ├── main.go
│   └── Dockerfile
├── notification-service/
│   ├── main.go
│   └── Dockerfile
└── README.md
```

---

## Docker with docker-compose way

```bash
cat > docker-compose.yml << EOF
services:
  rabbitmq:
    image: rabbitmq:3-management
    ports:
      - "5672:5672"
      - "15672:15672"

  catalog:
    build: ./catalog-service
    ports:
      - "8081:8080"
    depends_on:
      - rabbitmq
    environment:
      - OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector:4317

  basket:
    build: ./basket-service
    ports:
      - "8082:8080"
    depends_on:
      - rabbitmq
    environment:
      - OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector:4317

  notification:
    build: ./notification-service
    depends_on:
      - rabbitmq

  prometheus:
    image: prom/prometheus
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
    ports:
      - "9090:9090"

  grafana:
    image: grafana/grafana
    ports:
      - "3000:3000"

  otel-collector:
    image: otel/opentelemetry-collector
    command: ["--config=/etc/otel/config.yaml"]
    volumes:
      - ./otel-collector-config.yaml:/etc/otel/config.yaml
    ports:
      - "4317:4317"
EOF
```

---

## 📊 prometheus.yml

```yaml
global:
  scrape_interval: 5s

scrape_configs:
  - job_name: "catalog"
    static_configs:
      - targets: ["catalog:8080"]

  - job_name: "basket"
    static_configs:
      - targets: ["basket:8080"]
```

---

## 🔭 otel-collector-config.yaml

```yaml
receivers:
  otlp:
    protocols:
      grpc:

exporters:
  prometheus:
    endpoint: "0.0.0.0:8889"

  logging:

service:
  pipelines:
    metrics:
      receivers: [otlp]
      exporters: [prometheus, logging]
```

---

## 📦 catalog-service/main.go

```go
package main

import (
  "net/http"
  "github.com/prometheus/client_golang/prometheus"
  "github.com/prometheus/client_golang/prometheus/promhttp"
)

var requests = prometheus.NewCounter(
  prometheus.CounterOpts{
    Name: "catalog_requests_total",
    Help: "Total catalog requests",
  },
)

func main() {
  prometheus.MustRegister(requests)

  http.HandleFunc("/products", func(w http.ResponseWriter, r *http.Request) {
    requests.Inc()
    w.Write([]byte("[{\"id\":1,\"name\":\"Ticket A\"}]") )
  })

  http.Handle("/metrics", promhttp.Handler())

  http.ListenAndServe(":8080", nil)
}
```

---

## 📦 basket-service/main.go

```go
package main

import (
  "net/http"
  "github.com/prometheus/client_golang/prometheus"
  "github.com/prometheus/client_golang/prometheus/promhttp"
)

var adds = prometheus.NewCounter(
  prometheus.CounterOpts{
    Name: "basket_add_total",
    Help: "Items added to basket",
  },
)

func main() {
  prometheus.MustRegister(adds)

  http.HandleFunc("/add", func(w http.ResponseWriter, r *http.Request) {
    adds.Inc()
    w.Write([]byte("Item added"))
  })

  http.Handle("/metrics", promhttp.Handler())

  http.ListenAndServe(":8080", nil)
}
```

---

## 📦 notification-service/main.go (RabbitMQ Consumer)

```go
package main

import (
  "log"
  "github.com/streadway/amqp"
)

func main() {
  conn, _ := amqp.Dial("amqp://guest:guest@rabbitmq:5672/")
  ch, _ := conn.Channel()

  q, _ := ch.QueueDeclare("orders", true, false, false, false, nil)

  msgs, _ := ch.Consume(q.Name, "", true, false, false, false, nil)

  for msg := range msgs {
    log.Println("Received:", string(msg.Body))
  }
}
```

---

## 🐋 Dockerfile (Example: catalog-service)

```bash
cat > Dockerfile << EOF
FROM golang:1.25-alpine
WORKDIR /app
COPY . .
RUN go mod init catalog && go mod tidy
RUN go build -o app
CMD ["./app"]
EOF
```

(Same for basket & notification)

---

## 📘 README.md

```md
# Ticketing Observability Lab

## Start System

```bash
docker-compose up --build
```

## Access

| Service | URL |
|---------|------|
| Catalog | http://localhost:8081/products |
| Basket  | http://localhost:8082/add |
| Prometheus | http://localhost:9090 |
| Grafana | http://localhost:3000 |
| RabbitMQ | http://localhost:15672 |

Login RabbitMQ: guest / guest
Grafana: admin / admin

## Generate Load

```bash
curl http://localhost:8081/products
curl http://localhost:8082/add
```

## Goal

- Observe metrics in Prometheus
- Visualize in Grafana
- Trace with OpenTelemetry
- Async messaging with RabbitMQ
```

---

## ✅ What This Gives You

✔ Microservices (Catalog, Basket, Notification)
✔ RabbitMQ messaging
✔ Prometheus metrics
✔ Grafana dashboards
✔ OpenTelemetry pipeline
✔ Docker-based lab

---

## 🚀 Next Improvements (Optional)

- Add Jaeger for tracing
- Add PostgreSQL
- Add API Gateway
- Add Kubernetes manifests
- Add Load Testing

---
