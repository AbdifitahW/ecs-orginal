terraform {
  source = "../modules/app-secrets"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  name               = "fider"
  jwt_secret_version = 1
}
