locals {
  common_tags = {
  	project = "${var.cfg.region}_${var.name}"
  	environment = "none"
  	managed_using = "OpenTofu"
  }
}

resource "opentelekomcloud_identity_project_v3" "this" {
  name        = "${var.cfg.region}_${var.name}"
  description = var.cfg.description
}

resource "opentelekomcloud_tms_tags_v1" "this" {
  tags {
    key   = "project"
    value = "${var.cfg.region}_${var.name}"
  }
}


#
# KMS+OBS related roles -- We need to allow access to at a top-level project
# so that SSE works
#
# This is a limitation of OBS+SSE-KMS
#
resource "opentelekomcloud_kms_key_v1" "obskey" {
  key_alias       = "${var.cfg.region}_${var.name}_obskey"
  pending_days    = "7"
  key_description = "OBS encryption key for ${var.cfg.region}_${var.name}"
  realm           = "${var.cfg.region}"
  is_enabled      = true

  tags = local.common_tags
}

