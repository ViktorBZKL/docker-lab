#!/bin/bash
# Полигон для «Охоты за контейнерами»: пять контейнеров для разведки.
set -e

echo ">> Убираю остатки предыдущего запуска (если были)..."
docker rm -f web-01 cache-01 db-01 sleeper-01 ghost-01 2>/dev/null || true

echo ">> Скачиваю образы (первый раз — несколько минут)..."
docker pull nginx:alpine
docker pull redis:7-alpine
docker pull postgres:16-alpine
docker pull alpine:latest

echo ">> Запускаю контейнеры..."
docker run -d --name web-01 -p 18080:80 nginx:alpine
docker run -d --name cache-01 redis:7-alpine
docker run -d --name db-01 -e POSTGRES_PASSWORD=hunter2 postgres:16-alpine
docker run -d --name sleeper-01 alpine:latest sleep 3600
docker run -d --name ghost-01 alpine:latest sh -c "echo 'я был здесь, но мне пора'; exit 1" || true

echo
echo ">> Полигон готов. Начинайте охоту: docker ps -a"
