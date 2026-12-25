terraform {
  source = "../modules/github-oidc"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "ecr" {
  config_path = "../ecr"
  mock_outputs = {
    repository_arn = "arn:aws:ecr:us-east-1:123456789012:repository/fider"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  name           = "fider"
  repository_arn = dependency.ecr.outputs.repository_arn
}
