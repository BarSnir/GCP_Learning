variable "location" {
  description = "Cloud KMS location"
  type        = string
  default     = "europe-west1"
}

variable "rotation_period" {
  description = "Automatic rotation period for the symmetric key"
  type        = string
  default     = "2592000s"
}
