terraform {
  source = "../modules/ses"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  name             = "fider"
  domain           = "weeserveyouth.com"
  mail_from_domain = "fider.weeserveyouth.com"
}
