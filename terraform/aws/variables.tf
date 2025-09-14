variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix for resources"
  type        = string
  default     = "mc-ipsec"
}

variable "vpc_cidr" {
  description = "CIDR for AWS VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "private_subnets" {
  description = "Private subnet CIDRs"
  type        = list(string)
  default     = ["10.10.1.0/24", "10.10.2.0/24"]
}

variable "public_subnets" {
  description = "Public subnet CIDRs"
  type        = list(string)
  default     = ["10.10.11.0/24", "10.10.12.0/24"]
}

variable "onprem_public_ip" {
  description = "On-prem public IP for Customer Gateway"
  type        = string
  default     = "0.0.0.0" # replace
}

variable "onprem_asn" {
  description = "On-prem ASN (for dynamic routing if used)"
  type        = number
  default     = 65010
}

