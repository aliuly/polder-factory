resource "opentelekomcloud_identity_group_v3" "admins" {
  name        = "${var.cfg.region}_${var.name}_admins"
  description = "${var.cfg.region}_${var.name} project's admins"
}

resource "opentelekomcloud_identity_group_v3" "ops" {
  name        = "${var.cfg.region}_${var.name}_ops"
  description = "${var.cfg.region}_${var.name} project's ops"
}

resource "opentelekomcloud_identity_group_v3" "guests" {
  name        = "${var.cfg.region}_${var.name}_guests"
  description = "${var.cfg.region}_${var.name} project's guests"
}

resource "opentelekomcloud_identity_role_assignment_v3" "admin_assign_1" {
  group_id   = opentelekomcloud_identity_group_v3.admins.id
  project_id = opentelekomcloud_identity_project_v3.this.id
  role_id    = var.custom_role_ids.adm
}

resource "opentelekomcloud_identity_role_assignment_v3" "admin_assign_2" {
  group_id   = opentelekomcloud_identity_group_v3.admins.id
  domain_id  = var.domain_id
  all_projects = true
  role_id    = opentelekomcloud_identity_role_v3.obs_admin.id
}

resource "opentelekomcloud_identity_role_assignment_v3" "admin_assign_3" {
  group_id   = opentelekomcloud_identity_group_v3.admins.id
  domain_id  = var.domain_id
  all_projects = true
  role_id    = opentelekomcloud_identity_role_v3.obs_kms.id
}


resource "opentelekomcloud_identity_role_assignment_v3" "guest_assign_1" {
  group_id   = opentelekomcloud_identity_group_v3.guests.id
  project_id = opentelekomcloud_identity_project_v3.this.id
  role_id    = var.custom_role_ids.guest
}

resource "opentelekomcloud_identity_role_assignment_v3" "guest_assign_2" {
  group_id   = opentelekomcloud_identity_group_v3.guests.id
  domain_id  = var.domain_id
  all_projects = true
  role_id    = opentelekomcloud_identity_role_v3.obs_guest.id
}

resource "opentelekomcloud_identity_role_assignment_v3" "guest_assign_3" {
  group_id   = opentelekomcloud_identity_group_v3.guests.id
  domain_id  = var.domain_id
  all_projects = true
  role_id    = opentelekomcloud_identity_role_v3.obs_kms.id
}

resource "opentelekomcloud_identity_role_assignment_v3" "ops_assign_1" {
  group_id   = opentelekomcloud_identity_group_v3.ops.id
  project_id = opentelekomcloud_identity_project_v3.this.id
  role_id    = var.custom_role_ids.ops
}

resource "opentelekomcloud_identity_role_assignment_v3" "ops_assign_2" {
  group_id   = opentelekomcloud_identity_group_v3.ops.id
  domain_id  = var.domain_id
  all_projects = true
  role_id    = opentelekomcloud_identity_role_v3.obs_admin.id
}

resource "opentelekomcloud_identity_role_assignment_v3" "ops_assign_3" {
  group_id   = opentelekomcloud_identity_group_v3.ops.id
  domain_id  = var.domain_id
  all_projects = true
  role_id    = opentelekomcloud_identity_role_v3.obs_kms.id
}

