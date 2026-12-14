terraform {
  source = "../modules/sg"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}
dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id = "vpc-000000"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]

}
inputs = {
  name   = "fider"
  vpc_id = dependency.vpc.outputs.vpc_id
}
