terraform {
  source = "../modules/rds"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}
dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    private_subnet_ids = ["subnet-00000000", "subnet-11111111"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "sg" {
  config_path = "../sg"
  mock_outputs = {
    rds_sg_id = "sg-000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}
inputs = {
  name                = "fider"
  db_password_version = 1
  private_subnet_ids  = dependency.vpc.outputs.private_subnet_ids
  rds_sg_id           = dependency.sg.outputs.rds_sg_id
}
