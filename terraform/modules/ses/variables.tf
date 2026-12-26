variable "name" {
  description = "Name, used as a prefix for resource names"
  type        = string
}

variable "domain" {
  description = "Email domain"
  type        = string
}

variable "mail_from_domain" {
  description = "Subdomain used for bounces (MAIL FROM)"
  type        = string
}
