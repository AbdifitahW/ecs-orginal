variable "private_subnet_ids" {
  description = "Values of private subnets ids"
  type        = list(string)
}

variable "name" {
  description = "Name, used as a prefix for resource names"
  type        = string
}

variable "instance_class" {
  description = "RDS instance type"
  type        = string
  default     = "db.t4g.micro"
}

variable "multi_az" {
  description = "Multi Availability zones for DB"
  type        = bool
  default     = false
}

variable "allocated_storage" {
  description = "Size of DB instance in GB"
  default     = 20
  type        = number
}

variable "deletion_protection" {
  description = "Protection from deleting DB instance"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skips taking a final snapshot when database is destroyed (True for testing)"
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Days to keep backups"
  type        = number
  default     = 1
}

variable "engine_version" {
  description = "Postgres major version"
  type        = string
  default     = "17"
}

variable "rds_sg_id" {
  description = "RDS Security group ID"
  type        = string
}

variable "db_password_version" {
  type        = number
  description = "DB Write Only password version"
  default     = 1

}
