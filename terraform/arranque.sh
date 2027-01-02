#!/bin/bash
# Script de arranque de la VM de Airbyte: corre como root en cada encendido.
# La primera vez instala Docker, abctl y Airbyte; después solo vuelve a levantar Airbyte.
set -euo pipefail

export HOME=/root
marca=/var/lib/airbyte-instalado

# El NAT puede tardar en estar listo en el primer encendido
for _ in $(seq 1 30); do
    curl -fsS -o /dev/null https://get.airbyte.com && break
    sleep 10
done

if ! command -v docker >/dev/null; then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y docker.io
fi
systemctl enable --now docker

if ! command -v abctl >/dev/null; then
    curl -LsfS https://get.airbyte.com | bash -
fi

# La marca se crea solo si la instalación terminó bien, para reintentarla si falló
if [[ ! -f "$marca" ]]; then
    abctl local install --no-browser --low-resource-mode
    touch "$marca"
else
    docker start airbyte-abctl-control-plane
fi
