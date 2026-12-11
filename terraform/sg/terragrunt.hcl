terraform {
  source = "../modules/sg"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}
dependency "vpc" {
  config_path = "../vpc"
}
inputs = {
  name   = "fider"
  vpc_id = dependency.vpc.outputs.id
}
