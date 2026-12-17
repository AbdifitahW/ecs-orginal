terraform_binary = "tofu"

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket       = "fider-tf-state"
    key          = "${path_relative_to_include()}/fider.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

locals {
  project = "fider"
}

generate "providers" {
  path      = "providers.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy = "OpenTofu"
      Project = "${local.project}"
      Stack = "${path_relative_to_include()}"
    }
  }
}
EOF
}
