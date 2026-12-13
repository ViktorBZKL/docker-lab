#!/bin/bash
# Уборка после «Охоты за контейнерами».
docker rm -f web-01 cache-01 db-01 sleeper-01 ghost-01 2>/dev/null || true
echo "Полигон убран."
