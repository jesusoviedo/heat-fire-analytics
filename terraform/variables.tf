variable "project_id" {
  description = "Id del proyecto de GCP"
  type        = string
  default     = "heat-fire-analytics-rj92"
}

variable "region" {
  description = "Región de la subred, el NAT y la política de apagado"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Zona de la VM de Airbyte"
  type        = string
  default     = "us-central1-a"
}

variable "tipo_maquina" {
  description = "Tipo de máquina de la VM. Airbyte pide 4 CPU y 8 GB para usar el Connector Builder"
  type        = string
  default     = "e2-standard-4"
}
