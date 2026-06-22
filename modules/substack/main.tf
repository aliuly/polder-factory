locals {
  common_tags = {
  	project = var.name
  	environment = "none"
  	managed_using = "OpenTofu"
  }
}

