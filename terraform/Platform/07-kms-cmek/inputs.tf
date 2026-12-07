variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west1"
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "europe-west1-b"
}

variable "network_name" {
  description = "VPC network name"
  type        = string
  default     = "cmek-network"
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
  default     = "cmek-subnet"
}

variable "machine_type" {
  description = "VM machine type"
  type        = string
  default     = "e2-micro"
}
