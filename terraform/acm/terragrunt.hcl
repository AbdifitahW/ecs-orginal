terraform {
  source = "../modules/acm"
}
include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  name         = "fider"
  fider_domain = "feedback.weeserveyouth.com"
  zone_id      = "dc301fa88188a2fcce9775a3e46214a0"
}
