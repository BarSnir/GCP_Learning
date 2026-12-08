variable "project_id" {
  description = "Active GCP project supplied at execution time."
  type        = string
}

variable "region" {
  description = "Lab region."
  type        = string
  default     = "europe-west1"
}

variable "zone" {
  description = "Lab zone."
  type        = string
  default     = "europe-west1-b"
}

variable "data_disk_size_gb" {
  description = "Data disk size in GB."
  type        = number
  default     = 20
}
