
output "project_name" {
  value = "${opentelekomcloud_identity_project_v3.this.name}"
}
output "project_id" {
  value = opentelekomcloud_identity_project_v3.this.id
}

output "region" {
  value = var.cfg.region
}

output "agencies" {
  value = var.cfg.agencies
}

output "bucket_prefix" {
  value = local.bucket_prefix
}

output "obs_key_id" {
  value = opentelekomcloud_kms_key_v1.obskey.id
}

output "obs_logging_bucket_id" {
  value = opentelekomcloud_obs_bucket.obslogs.id
}

output "obs_tfstate_bucket" {
  value = opentelekomcloud_obs_bucket.tfstate.id
}

# Created groups
output "groups" {
  value = {
    admins = opentelekomcloud_identity_group_v3.admins.name
    ops =  opentelekomcloud_identity_group_v3.ops.name
    guests =  opentelekomcloud_identity_group_v3.guests.name
  }
}
