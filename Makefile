.DEFAULT_GOAL := ayuda

PROYECTO ?= heat-fire-analytics-rj92
ZONA ?= us-central1-a
VM ?= airbyte
AIRBYTE_PUERTO_LOCAL ?= 8000
GCE := --zone=$(ZONA) --project=$(PROYECTO)
TF := terraform -chdir=terraform

.PHONY: ayuda airbyte-up airbyte-down tf-init tf-plan tf-apply

## Lista los comandos
ayuda:
	@awk '/^## / { texto = substr($$0, 4); next } \
		/^[a-z-]+:/ && texto { split($$0, regla, ":"); printf "  make %-20s %s\n", regla[1], texto } \
		{ texto = "" }' $(MAKEFILE_LIST)

## Enciende la VM de Airbyte y abre el túnel a la interfaz (Ctrl+C lo cierra)
airbyte-up:
	@if ss -ltn | grep -q ':$(AIRBYTE_PUERTO_LOCAL) '; then \
		echo "El puerto $(AIRBYTE_PUERTO_LOCAL) está ocupado: make airbyte-up AIRBYTE_PUERTO_LOCAL=8001"; \
		exit 1; \
	fi
	gcloud compute instances start $(VM) $(GCE)
	@echo "Con el túnel abierto, Airbyte queda en http://localhost:$(AIRBYTE_PUERTO_LOCAL)"
	@echo "Si todavía está arrancando, se reintenta cada 30 segundos (la instalación inicial tarda)."
	@trap 'exit 0' INT; \
	for intento in $$(seq 1 60); do \
		gcloud compute start-iap-tunnel $(VM) 8000 \
			--local-host-port=localhost:$(AIRBYTE_PUERTO_LOCAL) $(GCE) && exit 0; \
		sleep 30; \
	done; \
	echo "No se pudo abrir el túnel. Revisar el script de arranque (ver docs/despliegue-gcp.md)"; \
	exit 1

## Apaga la VM de Airbyte
airbyte-down:
	gcloud compute instances stop $(VM) $(GCE)

## Inicializa Terraform con el estado en el bucket de GCS
tf-init:
	$(TF) init

## Muestra los cambios de infraestructura, sin aplicarlos
tf-plan:
	$(TF) plan

## Crea o actualiza la infraestructura en GCP (pide confirmación)
tf-apply:
	$(TF) apply
