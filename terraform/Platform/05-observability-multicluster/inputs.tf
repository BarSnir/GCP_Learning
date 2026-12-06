variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west1"
}

variable "zone_a" {
  description = "Zone for cluster A"
  type        = string
  default     = "europe-west1-b"
}

variable "zone_b" {
  description = "Zone for cluster B"
  type        = string
  default     = "europe-west1-c"
}

variable "network_name" {
  type    = string
  default = "mesh-mc-network"
}

variable "subnet_name" {
  type    = string
  default = "mesh-mc-subnet"
}

variable "machine_type" {
  type    = string
  default = "e2-standard-2"
}

variable "cluster_a_name" {
  type    = string
  default = "mesh-mc-a"
}

variable "cluster_b_name" {
  type    = string
  default = "mesh-mc-b"
}

variable "membership_a_name" {
  type    = string
  default = "mesh-mc-a-membership"
}

variable "membership_b_name" {
  type    = string
  default = "mesh-mc-b-membership"
}
