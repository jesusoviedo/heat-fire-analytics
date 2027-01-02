# Infraestructura de Airbyte en GCP. MotherDuck queda afuera: es un servicio aparte.
# Los pasos previos (proyecto, APIs, bucket del estado y permisos) están en docs/despliegue-gcp.md.

terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }

  # El backend no admite variables
  backend "gcs" {
    bucket = "heat-fire-analytics-rj92-tfstate"
    prefix = "terraform/state"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Red propia: la red default trae SSH abierto a todo internet
resource "google_compute_network" "airbyte" {
  name                    = "airbyte"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "airbyte" {
  name          = "airbyte"
  region        = var.region
  network       = google_compute_network.airbyte.id
  ip_cidr_range = "10.10.0.0/24"
}

# La VM no tiene IP pública: sale a internet por Cloud NAT
resource "google_compute_router" "airbyte" {
  name    = "airbyte"
  region  = var.region
  network = google_compute_network.airbyte.id
}

resource "google_compute_router_nat" "airbyte" {
  name                               = "airbyte"
  region                             = var.region
  router                             = google_compute_router.airbyte.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

resource "google_service_account" "airbyte_vm" {
  account_id   = "airbyte-vm"
  display_name = "VM de Airbyte"
}

# Única entrada a la VM: SSH y la interfaz de Airbyte, solo desde el rango de IAP
resource "google_compute_firewall" "iap" {
  name                    = "airbyte-permitir-iap"
  network                 = google_compute_network.airbyte.id
  source_ranges           = ["35.235.240.0/20"]
  target_service_accounts = [google_service_account.airbyte_vm.email]

  allow {
    protocol = "tcp"
    ports    = ["22", "8000"]
  }
}

# TODO: dar roles/compute.instanceAdmin.v1 al agente de servicio de Compute Engine
# (service-NUMERO_DE_PROYECTO@compute-system.iam.gserviceaccount.com), que es quien apaga la VM.
# La service account terraform no puede otorgar roles del proyecto, así que por ahora lo hace
# la cuenta admin con gcloud, antes del primer apply (ver docs/despliegue-gcp.md).
resource "google_compute_resource_policy" "apagado_diario" {
  name   = "airbyte-apagado-diario"
  region = var.region

  instance_schedule_policy {
    time_zone = "America/Argentina/Buenos_Aires"

    vm_stop_schedule {
      schedule = "0 23 * * *"
    }
  }
}

resource "google_compute_instance" "airbyte" {
  name         = "airbyte"
  machine_type = var.tipo_maquina
  zone         = var.zone

  allow_stopping_for_update = true
  resource_policies         = [google_compute_resource_policy.apagado_diario.self_link]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 30
      type  = "pd-balanced"
    }
  }

  # Sin bloque access_config: la VM no tiene IP pública
  network_interface {
    subnetwork = google_compute_subnetwork.airbyte.id
  }

  service_account {
    email  = google_service_account.airbyte_vm.email
    scopes = ["cloud-platform"]
  }

  # Como metadata y no como metadata_startup_script, para que un cambio no recree la VM
  metadata = {
    startup-script = file("${path.module}/arranque.sh")
  }

  # El script de arranque necesita salida a internet desde el primer encendido
  depends_on = [google_compute_router_nat.airbyte]
}

# TODO: cuenta para que Prefect prenda y apague la VM (solo compute.instances.start y stop).
# TODO: Workload Identity Federation para que GitHub Actions corra Terraform sin claves.
# TODO: rol Viewer para el profesor en el proyecto. Necesita su correo, que no va en el repo,
# y que quien aplique pueda otorgar roles del proyecto.
