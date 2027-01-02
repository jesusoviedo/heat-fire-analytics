# Infraestructura con Terraform

## Qué hace

Define en GCP la VM de Airbyte y lo que necesita: una red propia, salida a internet por Cloud NAT, acceso solo por IAP, una service account sin roles y el apagado diario a las 23:00 (America/Argentina/Buenos_Aires). La VM es una `e2-standard-4` con 30 GB de disco y sin IP pública.

MotherDuck no se define acá.

## Archivos

| Archivo | Contenido |
|---|---|
| [main.tf](main.tf) | Backend, provider y recursos |
| [variables.tf](variables.tf) | Variables de entrada |
| [outputs.tf](outputs.tf) | Nombre y zona de la VM |
| [arranque.sh](arranque.sh) | Script que instala y levanta Airbyte en cada encendido |
| [terraform.tfvars.example](terraform.tfvars.example) | Plantilla de `terraform.tfvars`, que git ignora |
| [.terraform.lock.hcl](.terraform.lock.hcl) | Versión fijada del provider |

## Configuración

Antes de usarlo hay que preparar el proyecto, como explica la [guía de despliegue](../docs/despliegue-gcp.md).

| Variable | Valor predeterminado |
|---|---|
| `project_id` | `heat-fire-analytics-rj92` |
| `region` | `us-central1` |
| `zone` | `us-central1-a` |
| `tipo_maquina` | `e2-standard-4` |

Para cambiar alguna, copiar `terraform.tfvars.example` a `terraform.tfvars`. El estado se guarda en el bucket `heat-fire-analytics-rj92-tfstate`, con el prefijo `terraform/state`.

## Ejecución

Desde la raíz del repositorio:

```bash
# descarga el provider y conecta el estado
make tf-init
# muestra qué se va a crear o cambiar
make tf-plan
# aplica los cambios, previa confirmación
make tf-apply
```

Para usar Airbyte:

```bash
# enciende la VM y abre el túnel a http://localhost:8000
make airbyte-up
# apaga la VM
make airbyte-down
```
