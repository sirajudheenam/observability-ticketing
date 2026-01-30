# Project name
PROJECT = ticketing-microservices-app
# DOCKER_REPO = sirajudheenam
# Docker compose command
DC = docker compose

# Default target
.PHONY: help
help:
	@echo "Available commands:"
	@echo "  make up        -> Start all services"
	@echo "  make down      -> Stop all services"
	@echo "  make build     -> Build all services"
	@echo "  make rebuild   -> Rebuild without cache"
	@echo "  make restart   -> Restart all services"
	@echo "  make logs      -> Show logs"
	@echo "  make ps        -> Show running containers"
	@echo "  make clean     -> Remove containers, volumes, images"

# Start containers
.PHONY: up
up:
	$(DC) up -d

# Stop containers
.PHONY: down
down:
	$(DC) down

# Build services
.PHONY: build
build:
	$(DC) build

# Rebuild without cache
.PHONY: rebuild
rebuild:
	$(DC) build --no-cache

# Restart services
.PHONY: restart
restart:
	$(DC) down
	$(DC) up -d

# Show logs
.PHONY: logs
logs:
	$(DC) logs -f

# Show running containers
.PHONY: ps
ps:
	$(DC) ps

# Clean everything (DANGEROUS: removes volumes & images)
.PHONY: clean
clean:
	$(DC) down -v --rmi all --remove-orphans

.PHONY: push
push:
# 	docker tag 
	docker compose push
