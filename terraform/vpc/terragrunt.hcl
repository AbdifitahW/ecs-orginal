terraform {
  source = "../modules/vpc"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  public_subnets = {
    "us-east-1a" = "10.0.0.0/20"
    "us-east-1b" = "10.0.16.0/20"
    "us-east-1c" = "10.0.32.0/20"
  }
  private_subnets = {
    "us-east-1a" = "10.0.128.0/20"
    "us-east-1b" = "10.0.144.0/20"
    "us-east-1c" = "10.0.160.0/20"
  }

  name = "fider"
}
