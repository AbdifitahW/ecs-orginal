terraform {
  source = "../modules/alb"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}
dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id            = "vpc-000000"
    public_subnet_ids = ["subnet-00000000", "subnet-11111111"]
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]

}
dependency "sg" {
  config_path = "../sg"
  mock_outputs = {
    alb_sg_id = "sg-000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}
dependency "acm" {
  config_path = "../acm"
  mock_outputs = {
    acm_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}
inputs = {
  name                = "fider"
  zone_id             = "dc301fa88188a2fcce9775a3e46214a0"
  domain_name         = "feedback.weeserveyouth.com"
  acm_certificate_arn = dependency.acm.outputs.acm_certificate_arn
  alb_sg_id           = dependency.sg.outputs.alb_sg_id
  public_subnet_ids   = dependency.vpc.outputs.public_subnet_ids
  vpc_id              = dependency.vpc.outputs.vpc_id
}
