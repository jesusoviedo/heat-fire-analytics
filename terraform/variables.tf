variable "project_id" {
  description = "Id del proyecto de GCP"
  type        = string
}

variable "region" {
  description = "Región de la subred, el NAT y la política de apagado"
  type        = string
}

variable "zone" {
  description = "Zona de la VM de Airbyte"
  type        = string
}

variable "tipo_maquina" {
  description = "Tipo de máquina de la VM. e2-standard-2 con abctl en low-resource mode; si el import de conectores falla, usar e2-standard-4 y reinstalar sin --low-resource-mode"
  type        = string
  default     = "e2-standard-2"
}
