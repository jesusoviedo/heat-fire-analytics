# Infraestructura con Terraform

## Qué hace

Define en GCP la VM de Airbyte y lo que necesita: una red propia, salida a internet por Cloud NAT, acceso solo por IAP, una service account sin roles y el apagado diario a las 23:00 (America/Argentina/Buenos_Aires). La VM es una `e2-standard-2` con 30 GB de disco y sin IP pública, y Airbyte se instala en low-resource mode. Para agrandarla, ver [Si la VM se queda corta](../docs/despliegue-gcp.md#si-la-vm-se-queda-corta).

MotherDuck no se define acá.

## Archivos

| Archivo | Contenido |
|---|---|
| [main.tf](main.tf) | Backend, provider y recursos |
| [variables.tf](variables.tf) | Variables de entrada |
| [outputs.tf](outputs.tf) | Nombre y zona de la VM |
| [arranque.sh](arranque.sh) | Script que instala y levanta Airbyte en cada encendido |
| [.terraform.lock.hcl](.terraform.lock.hcl) | Versión fijada del provider |

## Configuración

Antes de usarlo hay que preparar el proyecto, como explica la [guía de despliegue](../docs/despliegue-gcp.md).

| Variable | De dónde sale |
|---|---|
| `project_id` | `GCP_PROYECTO` en `.env` |
| `region` | `GCP_REGION` en `.env` |
| `zone` | `GCP_ZONA` en `.env` |
| `tipo_maquina` | [variables.tf](variables.tf): `e2-standard-2` |

El `Makefile` lee el `.env` de la raíz (ver [.env.example](../.env.example)) y pasa esos valores a Terraform, así que hay que usarlo a través de `make`. El tipo de máquina está versionado porque es una decisión del grupo.

El estado se guarda en el bucket `<GCP_PROYECTO>-tfstate`, con el prefijo `terraform/state`. Si se cambia `GCP_PROYECTO`, volver a correr `make tf-init`.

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
