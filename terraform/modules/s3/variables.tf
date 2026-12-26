variable "name" {
  description = "Name, used as a prefix for resource names"
  type        = string
}

variable "force_destroy" {
  default     = false
  type        = bool
  description = "Allow S3 blobs bucket to be deleted in testing (set to true)"

}
