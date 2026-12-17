terraform {
  source = "../modules/ecr"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  name = "fider"
}
