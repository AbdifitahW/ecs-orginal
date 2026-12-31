variable "name" {
  description = "Name, used as a prefix for resource names"
  type        = string
}

variable "fider_domain" {
  description = "Fider subdomain URL"
  type        = string
}

variable "zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}
