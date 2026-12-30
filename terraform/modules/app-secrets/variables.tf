variable "name" {
  description = "Name, used as a prefix for resource names"
  type        = string
}

variable "jwt_secret_version" {
  type        = number
  description = "JWT Secert version"
  default     = 1
}
