variable "cidr_block" {
  description = "IPv4 CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "Map of AZ => CIDR for pubic subnets"
  type        = map(string)
}

variable "private_subnets" {
  description = "Map of AZ => CIDR for private subnets"
  type        = map(string)
}

