# 🎟️ Ticketing Observability Stack (Kubernetes + Helm)
# Catalog + Basket + RabbitMQ + Prometheus + Grafana + OpenTelemetry


## 📁 Project Structure

---
```bash
kubectl create configmap otel-config \
  --from-file=otel.yaml=otel-collector-config.yaml \
  -n ticketing

kubectl get configmap otel-config -n ticketing

```



```bash
kubectl apply -f k8s-manifests/namespace.yaml
```

### 2️⃣ Build & Push Images

```bash
docker build -t sirajudheenam/basket-service ../basket-service
docker push sirajudheenam/basket-service
docker build -t sirajudheenam/catalog-service ../catalog-service
docker push sirajudheenam/catalog-service
docker build -t sirajudheenam/notification-service ../notification-service
docker push sirajudheenam/notification-service
```

### Automate this

```bash
cat > build-and-push.sh <<EOF
#!/bin/bash

DOCKER_USER="sirajudheenam"
TAG="v1.0.2"

SERVICES=("catalog" "basket" "notification")

for SERVICE in "${SERVICES[@]}"
do
  echo "Building $SERVICE..."

  docker build \
    -t $DOCKER_USER/$SERVICE-service:$TAG \
    -t $DOCKER_USER/$SERVICE-service:latest \
    ../appv1/$SERVICE-service

  echo "Pushing $SERVICE..."

  docker push $DOCKER_USER/$SERVICE-service:$TAG
  docker push $DOCKER_USER/$SERVICE-service:latest
done
EOF

```

### 3️⃣ Install Helm Chart

```bash
helm install ticketing ./helm-ticketing -n ticketing

kubectl -n ticketing get deploy 
kubectl -n ticketing get pods 

kubectl -n ticketing logs otel-77596c8cb4-zdnxn

# Upgrade Helm after changing config files in template
helm upgrade ticketing ./helm-ticketing -n ticketing
# Wait:
kubectl rollout status deployment/otel -n ticketing


```

### 4️⃣ Verify

```bash
kubectl get pods -n ticketing
kubectl get svc -n ticketing

kubectl logs deployment/otel -n ticketing
kubectl get svc otel -n ticketing


```

---

## ✅ What You Get

✔ Full Helm chart
✔ Scalable microservices
✔ Service discovery
✔ Observability ready
✔ Ingress routing
✔ Cloud-ready

---

## 🔜 Recommended Next Steps

- Add ConfigMaps for Prometheus + OTEL
- Add HPA (autoscaling)
- Add Jaeger/Tempo
- Add Persistent Volumes
- Add ArgoCD/GitOps

---



Love that answer 😄🔥 — “all” means you’re serious about mastering this. Let’s do this properly.

I’ll give you a **clean roadmap** and then start with Step 1. You can follow it like a course.

---

# 🗺️ Your Observability Mastery Roadmap

We’ll build a **real production-style platform**:

✅ 1. Distributed Tracing (Jaeger)
✅ 2. RabbitMQ Metrics
✅ 3. Autoscaling (HPA)
✅ 4. CI/CD (GitHub Actions)
✅ 5. Security (TLS + Secrets)

When you finish this, you’ll be operating at **Senior / Architect level**.

---

# 🚀 STEP 1 — Add Jaeger (Tracing UI)

Right now:

OTEL collects traces → logs them ❌
We want:

OTEL → Jaeger → UI ✅

---

## 🟢 1.1 Add Jaeger to Helm

Create file:

```
templates/jaeger.yaml
```

Add:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: jaeger
spec:
  replicas: 1
  selector:
    matchLabels:
      app: jaeger
  template:
    metadata:
      labels:
        app: jaeger
    spec:
      containers:
      - name: jaeger
        image: jaegertracing/all-in-one:1.53
        ports:
        - containerPort: 16686
        - containerPort: 4317
---
apiVersion: v1
kind: Service
metadata:
  name: jaeger
spec:
  selector:
    app: jaeger
  ports:
  - name: ui
    port: 16686
    targetPort: 16686
  - name: otlp
    port: 4317
    targetPort: 4317
```

---

## 🟢 1.2 Update OTEL Config → Send to Jaeger

Edit:

`otel-collector-config.yaml`

Change to:

```yaml
receivers:
  otlp:
    protocols:
      grpc:
      http:

exporters:
  jaeger:
    endpoint: jaeger:4317
    tls:
      insecure: true

  prometheus:
    endpoint: "0.0.0.0:8889"

service:
  pipelines:
    traces:
      receivers: [otlp]
      exporters: [jaeger]

    metrics:
      receivers: [otlp]
      exporters: [prometheus]
```

Update ConfigMap:

```bash
kubectl delete configmap otel-config -n ticketing

kubectl create configmap otel-config \
  --from-file=otel.yaml=otel-collector-config.yaml \
  -n ticketing
```

---

## 🟢 1.3 Upgrade Helm

```bash
helm upgrade ticketing ./helm-ticketing -n ticketing
```

---

## 🟢 1.4 Access Jaeger

Port-forward:

```bash
kubectl port-forward svc/jaeger 16686:16686 -n ticketing
```

Open:

```
http://localhost:16686
```

You should see traces soon ✅

---

# ✅ STEP 1 DONE → You Have Tracing

---

# 🚀 STEP 2 — RabbitMQ Metrics

Enable Prometheus plugin.

Edit RabbitMQ deployment:

```yaml
env:
- name: RABBITMQ_SERVER_ADDITIONAL_ERL_ARGS
  value: "-rabbitmq_prometheus true"
```

Expose port:

```yaml
- containerPort: 15692
```

Service:

```yaml
- name: metrics
  port: 15692
```

Then add to Prometheus scrape config.

---

# 🚀 STEP 3 — Autoscaling (HPA)

Add file:

```
templates/hpa.yaml
```

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: catalog-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: catalog
  minReplicas: 2
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 60
```

(Repeat for basket.)

Requires metrics-server.

---

# 🚀 STEP 4 — CI/CD (GitHub Actions)

Create:

```
.github/workflows/deploy.yml
```

```yaml
name: Deploy

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v3

    - name: Build Images
      run: |
        docker build -t sirajudheenam/catalog ./catalog
        docker build -t sirajudheenam/basket ./basket

    - name: Push
      run: |
        docker push sirajudheenam/catalog
        docker push sirajudheenam/basket

    - name: Deploy
      run: |
        helm upgrade ticketing ./helm-ticketing
```

(You’ll add secrets later.)

---

# 🚀 STEP 5 — Security (TLS + Secrets)

## Secrets

```bash
kubectl create secret generic rabbitmq-secret \
  --from-literal=user=admin \
  --from-literal=pass=secret123 \
  -n ticketing
```

Use in Deployment.

---

## TLS (Ingress)

Install cert-manager later and add:

```yaml
tls:
- hosts:
  - ticketing.example.com
  secretName: ticketing-tls
```

---

# 🎯 What You Now Have

After “all” is done:

✅ Tracing (Jaeger)
✅ Metrics (Prometheus)
✅ Dashboards (Grafana)
✅ Messaging metrics
✅ Auto scaling
✅ CI/CD
✅ TLS Security

This is **enterprise-grade platform engineering**.

---

# 📌 Important (Real Talk)

If you build this fully and understand it:

👉 You are ready for Senior Cloud / DevOps roles.

No joke.

---

## Next Move

Let’s not overload you.

Start with:

👉 STEP 1 (Jaeger)

Do that now.

Then tell me:

✅ “Jaeger working”

or paste error.

I’ll walk you through until everything works 💪


----

```bash
kubectl -n ticketing logs otel-7f6f77cd66-bzlts
Error: failed to get config: cannot unmarshal the configuration: decoding failed due to the following error(s):

'exporters' unknown type: "jaeger" for id: "jaeger" (valid values: [otlp_http otlphttp prometheusremotewrite debug nop otlp file kafka prometheus zipkin otlp_grpc])


```

## Helm Operations

```bash
helm upgrade ticketing ./helm-ticketing -n ticketing --install

kubectl get pods -A


kubectl delete configmap otel-config -n ticketing

kubectl create configmap otel-config \
  --from-file=otel.yaml=otel-collector-config.yaml \
  -n ticketing


helm uninstall ticketing -n ticketing


helm upgrade ticketing ./helm-ticketing \
  -n ticketing \
  --install \
  --set image.tag=v1.2.0


kubectl rollout restart deployment/otel -n ticketing

kubectl -n ticketing describe deploy otel

kubectl rollout restart deployment/otel -n ticketing

kubectl -n ticketing get deploy otel -o yaml

kubectl logs deployment/otel -n ticketing

# Generate traffic:
## Method 1 — Manual Traffic (Quick Test)
# Hit Catalog API
kubectl run tmp-curl --rm -it --image=curlimages/curl --restart=Never -n ticketing -- \
curl http://catalog/products

# Hit Basket API
kubectl run tmp-curl --rm -it --image=curlimages/curl --restart=Never -n ticketing -- \
curl http://basket/add

# ✅ Method 2 — Loop Traffic (Better for Dashboards)

kubectl run loadgen --rm -it --image=busybox --restart=Never -n ticketing -- sh

# Inside pod:
while true; do
  wget -qO- http://catalog/products
  wget -qO- http://basket/add
  sleep 1
done
# Press CTRL+C to stop.

basket_add_total


# ✅ Method 3 — From Your Browser (If Ingress Works)

# If you have Ingress:
http://ticketing.local/catalog/products
http://ticketing.local/basket/add

# 🔍 Check That Traffic Is Working
# 1️⃣ Prometheus

# Open:
http://localhost:9090

# Query:
catalog_requests_total


# You should see numbers increasing 📈

# 2️⃣ Grafana

# Explore → Prometheus

# Try:

rate(catalog_requests_total[1m])


# You should see live graph.

# 3️⃣ Jaeger (Tracing)

# Port-forward:

kubectl port-forward svc/jaeger 16686:16686 -n ticketing


# Open:

http://localhost:16686


# Service: catalog or basket

# Click Find Traces

# You should see traces 🟢

```