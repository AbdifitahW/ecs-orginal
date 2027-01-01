variable "name" {
  description = "Name, used as a prefix for resource names"
  type        = string
}

variable "domain_name" {
  description = "Fider Feedback URL"
  type        = string
}

variable "acm_certificate_arn" {
  description = "Fider Feedback Certificate ARN"
  type        = string

}

variable "zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}
variable "alb_sg_id" {
  description = "ALB security group ID"
  type        = string
}
variable "public_subnet_ids" {
  type        = list(string)
  description = "Public Subnet IDs"
}

variable "vpc_id" {
  type        = string
  description = "Fider VPC Id"

}
