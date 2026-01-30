#!/bin/bash

kill -9 $(lsof -t -i :8080)

PORTS=(
    9090
    3000
    16686
    15672
    8081
    8082
)

for PORT in "${PORTS[@]}"
do
    echo "killing process which uses port $PORT"
    kill -9 $(lsof -t -i :$PORT)
done

kubectl port-forward svc/prometheus 9090:9090 -n ticketing &
kubectl port-forward svc/grafana 3000:3000 -n ticketing &
kubectl port-forward svc/jaeger 16686:16686 -n ticketing &
kubectl port-forward svc/rabbitmq 15672:15672 -n ticketing &
kubectl port-forward svc/catalog 8081:80 -n ticketing &
kubectl port-forward svc/basket 8082:80 -n ticketing &
wait
# chmod +x forward.sh
# ./forward.sh

