#
# Projects
#
locals {
  custom_role_ids = {
  	ops = opentelekomcloud_identity_role_v3.ops_role.id
  	adm = opentelekomcloud_identity_role_v3.prjadm_role.id
  	guest = opentelekomcloud_identity_role_v3.prjguest_role.id
  }
  common_tags = {
        project = "root"
        environment = "none"
        managed_using = "OpenTofu"
  }
}

# Deploy only EU-DE projects
module "project_de" {
  for_each = { for k, v in var.projects : k => v if v.region == "eu-de" }
  providers = {
    opentelekomcloud           = opentelekomcloud.eu_de
  }
  source   = "./modules/project"
  name = each.key
  cfg = each.value
  domain_id = var.domain_id
  custom_role_ids = local.custom_role_ids
}

# Deploy only EU-NL projects
module "project_nl" {
  for_each = { for k, v in var.projects : k => v if v.region == "eu-nl" }
  providers = {
    opentelekomcloud           = opentelekomcloud.eu_nl
  }
  source   = "./modules/project"
  name = each.key
  cfg = each.value
  domain_id = var.domain_id
  custom_role_ids = local.custom_role_ids
}
