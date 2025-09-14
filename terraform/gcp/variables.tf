variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "network_cidr" {
  description = "GCP VPC CIDR"
  type        = string
  default     = "10.20.0.0/16"
}

variable "subnet_cidrs" {
  description = "Subnets for GCP"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "onprem_public_ip" {
  description = "On-prem public IP for HA VPN peer"
  type        = string
  default     = "0.0.0.0" # replace
}

