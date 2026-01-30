#!/bin/bash

DOCKER_USER="sirajudheenam"
TAG="1.0.0"

SERVICES=("catalog" "basket" "notification")

for SERVICE in "${SERVICES[@]}"
do
  echo "Building $SERVICE..."

  docker build \
    -t $DOCKER_USER/$SERVICE-service:$TAG \
    -t $DOCKER_USER/$SERVICE-service:latest \
    ./$SERVICE-service

  echo "Pushing $SERVICE..."

  docker push $DOCKER_USER/$SERVICE-service:$TAG
  docker push $DOCKER_USER/$SERVICE-service:latest
done
