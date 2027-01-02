# Despliegue en GCP desde cero

Guía para preparar el proyecto de GCP y desplegar Airbyte. Todo se corre en el WSL (Ubuntu) donde está el repositorio, no en Cloud Shell, porque Terraform y el túnel a Airbyte funcionan desde la máquina local.

Los pasos 1 a 5 y 8 ya se hicieron para `heat-fire-analytics-rj92` (01 y 02/01/2027). Los marcados como **sin probar** todavía no se ejecutaron.

En los comandos, reemplazar:

| Placeholder | Qué es |
|---|---|
| `CORREO_DEL_USUARIO` | El correo de la cuenta de Google con la que se trabaja |
| `ID_DE_LA_CUENTA` | El id de la cuenta de facturación, que muestra `gcloud billing accounts list` |

Los comandos toman el proyecto, la región y la zona del `.env` (ver el paso 2). Estos son los valores que usa el grupo:

| Qué | Valor |
|---|---|
| Proyecto | `heat-fire-analytics-rj92` |
| Región y zona | `us-central1`, `us-central1-a` |
| Bucket del estado de Terraform | `heat-fire-analytics-rj92-tfstate` |
| Service account de Terraform | `terraform@heat-fire-analytics-rj92.iam.gserviceaccount.com` |

## 1. Instalar gcloud CLI

Se instala desde el repositorio apt oficial. No usar snap, que en WSL necesita systemd.

```bash
sudo apt-get update && sudo apt-get install -y apt-transport-https ca-certificates gnupg curl
curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg
echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee /etc/apt/sources.list.d/google-cloud-sdk.list
sudo apt-get update && sudo apt-get install -y google-cloud-cli
gcloud --version
```

Fuente: [instalación de gcloud](https://cloud.google.com/sdk/docs/install).

## 2. Iniciar sesión y crear el proyecto

```bash
gcloud init
```

En WSL el navegador no se abre solo: el comando da un enlace para abrir en Windows y un código para pegar en la terminal. Después pide elegir un proyecto; se eligió *Create a new project*.

El id del proyecto tiene de 6 a 30 caracteres (minúsculas, números y guiones), empieza con una letra y es único en todo GCP.

Avisos que aparecieron y no impiden seguir:

| Aviso | Por qué sale | Qué hacer |
|---|---|---|
| `gio: ... Operation not supported` | WSL no puede abrir el navegador | Nada: el inicio de sesión se completa igual con el enlace |
| `Compute Engine API has not been used ... SERVICE_DISABLED` | El proyecto nuevo no tiene esa API habilitada, y por eso `gcloud init` no fija región ni zona | Se resuelve en el paso 4 |

### Configurar `.env`

El proyecto, la región y la zona se definen una sola vez, en el `.env` de la raíz del repositorio, y de ahí los leen el `Makefile`, Terraform y los comandos de esta guía. El nombre del bucket del estado se deduce del proyecto.

```bash
# crea .env sin pisar uno que ya exista
cp -n .env.example .env
```

Completar en `.env` la sección de GCP y cargarla en la terminal:

```bash
source .env
```

Los pasos que siguen usan esas variables, así que hay que repetir `source .env` en cada terminal nueva. Si `.env` ya existía sin la sección de GCP, copiarla desde `.env.example`.

## 3. Vincular la facturación

El proyecto necesita una cuenta de facturación activa. Se puede vincular en la consola (*Facturación > Vincular una cuenta de facturación*) o así:

```bash
gcloud billing accounts list
gcloud billing projects link ${GCP_PROYECTO} --billing-account=ID_DE_LA_CUENTA
```

Lo que pasó al hacerlo:

- Solo sirven las cuentas con `OPEN = True`. Las cerradas no se pueden vincular.
- Crear una cuenta nueva pide una retención temporal de 50 USD en la tarjeta para verificarla. Se evitó usando una cuenta abierta que ya existía.
- Una cuenta cerrada con saldo pendiente muestra *Reopen billing account* deshabilitado hasta pagar el saldo.
- Al quedar vinculado, se ve `billingEnabled: true`.

Conviene crear un presupuesto con alertas (*Facturación > Presupuestos y alertas*), por ejemplo de 10 USD.

## 4. Habilitar las APIs y fijar región y zona

```bash
gcloud config set project ${GCP_PROYECTO}
gcloud services enable compute.googleapis.com iam.googleapis.com iamcredentials.googleapis.com cloudresourcemanager.googleapis.com iap.googleapis.com
gcloud config set compute/region ${GCP_REGION}
gcloud config set compute/zone ${GCP_ZONA}
```

Las zonas de `us-central1` son `a`, `b`, `c` y `f`, y se listan con `gcloud compute zones list --filter="region:$GCP_REGION"`.

## 5. Crear la service account de Terraform y el bucket del estado

Terraform corre con una service account propia y guarda su estado en un bucket de GCS.

```bash
gcloud iam service-accounts create terraform --display-name="Terraform heat-fire"
gcloud projects add-iam-policy-binding ${GCP_PROYECTO} --member="serviceAccount:terraform@${GCP_PROYECTO}.iam.gserviceaccount.com" --role="roles/compute.admin"
gcloud projects add-iam-policy-binding ${GCP_PROYECTO} --member="serviceAccount:terraform@${GCP_PROYECTO}.iam.gserviceaccount.com" --role="roles/iam.serviceAccountUser"
gcloud projects add-iam-policy-binding ${GCP_PROYECTO} --member="serviceAccount:terraform@${GCP_PROYECTO}.iam.gserviceaccount.com" --role="roles/iam.serviceAccountAdmin"
```

Cada `add-iam-policy-binding` del proyecto imprime la política completa; es normal.

El bucket, con permiso para la service account y versionado:

```bash
gcloud storage buckets create gs://${GCP_PROYECTO}-tfstate --location=${GCP_REGION} --uniform-bucket-level-access
gcloud storage buckets add-iam-policy-binding gs://${GCP_PROYECTO}-tfstate --member="serviceAccount:terraform@${GCP_PROYECTO}.iam.gserviceaccount.com" --role="roles/storage.objectAdmin"
gcloud storage buckets update gs://${GCP_PROYECTO}-tfstate --versioning
```

## 6. Dar permiso para el apagado programado

**Sin probar.** La VM se apaga todos los días a las 23:00, y quien lo hace es el agente de servicio de Compute Engine. Necesita este rol **antes** del primer `apply`, y lo otorga la cuenta admin:

```bash
numero=$(gcloud projects describe ${GCP_PROYECTO} --format='value(projectNumber)')
gcloud projects add-iam-policy-binding ${GCP_PROYECTO} --member="serviceAccount:service-${numero}@compute-system.iam.gserviceaccount.com" --role="roles/compute.instanceAdmin.v1"
```

Fuente: [programación de instancias](https://cloud.google.com/compute/docs/instances/schedule-instance-start-stop).

## 7. Instalar Terraform

**Sin probar.** Desde el repositorio apt de HashiCorp:

```bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update && sudo apt-get install -y terraform
terraform version
```

Fuente: [instalación de Terraform](https://developer.hashicorp.com/terraform/install).

## 8. Configurar la impersonación

Terraform usa la service account sin clave JSON: el usuario propio recibe permiso para generar tokens en su nombre.

```bash
gcloud iam service-accounts add-iam-policy-binding terraform@${GCP_PROYECTO}.iam.gserviceaccount.com --member="user:CORREO_DEL_USUARIO" --role="roles/iam.serviceAccountTokenCreator"
gcloud auth application-default login --impersonate-service-account=terraform@${GCP_PROYECTO}.iam.gserviceaccount.com
```

Vuelve a aparecer `gio: ... Operation not supported`, y también acá se puede ignorar: las credenciales quedan guardadas en `~/.config/gcloud/application_default_credentials.json`. Ese archivo no se comparte ni se sube al repositorio.

## 9. Desplegar

**Sin probar.** Con lo anterior hecho, seguir el [README de terraform](../terraform/README.md):

```bash
make tf-init
make tf-plan
make tf-apply
```

La VM queda encendida al terminar el `apply`, y el script de arranque instala Airbyte en low-resource mode, lo que puede tardar hasta 30 minutos.

## 10. Entrar a Airbyte

**Sin probar.** La VM no tiene IP pública: se entra por un túnel de IAP.

```bash
make airbyte-up
```

La interfaz queda en http://localhost:8000 mientras el comando siga abierto. Si en la máquina ya hay un Airbyte local en ese puerto, poner `AIRBYTE_PUERTO_LOCAL=8001` en `.env` y entrar por ese puerto. Para apagar la VM: `make airbyte-down`.

La contraseña la genera `abctl` y se consulta en la VM:

```bash
gcloud compute ssh airbyte --zone=${GCP_ZONA} --project=${GCP_PROYECTO} --tunnel-through-iap --command="sudo -H abctl local credentials"
```

Para ver cómo fue el script de arranque:

```bash
gcloud compute ssh airbyte --zone=${GCP_ZONA} --project=${GCP_PROYECTO} --tunnel-through-iap --command="sudo journalctl -u google-startup-scripts.service"
```

Si el inicio de sesión de Airbyte falla por las cookies, la documentación indica reinstalar con `--insecure-cookies`. En la `e2-standard-2` hay que sumar también `--low-resource-mode`, para no perder ese modo.

Quien no sea dueño del proyecto necesita además el rol `roles/iap.tunnelResourceAccessor` para abrir el túnel.

## Si la VM se queda corta

**Sin probar.** La VM es una `e2-standard-2` con Airbyte en low-resource mode, que apaga el Connector Builder. Por eso los conectores propios se arman localmente en el Connector Builder, se exportan como YAML a `airbyte/connectors/` y se importan en la VM. Todavía no está probado si el import funciona en low-resource mode.

Si el import falla o la VM no alcanza:

1. Cambiar `tipo_maquina` a `e2-standard-4` y quitar `--low-resource-mode` de [arranque.sh](../terraform/arranque.sh), para que una VM nueva se instale igual. El cambio va en el valor predeterminado de [variables.tf](../terraform/variables.tf), que está versionado: así el `apply` de cualquier integrante usa el mismo tipo.
2. Aplicar el cambio. La VM se apaga, cambia de tipo y vuelve a prender sin perder el disco.

   ```bash
   make tf-apply
   ```

   Si estaba apagada, sigue apagada: se prende con `make airbyte-up`.
3. Reinstalar Airbyte en la VM, porque el script de arranque lo instala una sola vez:

   ```bash
   gcloud compute ssh airbyte --zone=${GCP_ZONA} --project=${GCP_PROYECTO} --tunnel-through-iap --command="sudo -H abctl local install --no-browser"
   ```

## Pendiente

- Cuenta para que Prefect prenda y apague la VM.
- Workload Identity Federation para GitHub Actions.
- Rol Viewer para el profesor.
