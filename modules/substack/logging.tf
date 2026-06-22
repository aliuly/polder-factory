#
# Create logging stuff
#
locals {
  local_logging  = (var.logging.days == 0 || var.logging.basename == "root") ? "" : "${var.bucket_prefix}--${var.logging.basename}--${var.project_id}"
  logging_bucket = var.logging.basename == "root" ? var.logging_bucket : local.local_logging
  logging_prefix = var.logging.basename == "root" ? "${var.bucket_prefix}${var.logging.cts_prefix}" : var.logging.cts_prefix
}

resource "opentelekomcloud_obs_bucket" "log_bucket_retention" {
  count    = local.local_logging == "" ? 0 : 1
  provider = opentelekomcloud.top_level
  bucket   = local.local_logging
  acl      = "private"
  tags     = local.common_tags

  lifecycle_rule {
    name    = "expire-old-logs"
    enabled = true
    expiration {
      days = var.logging.days
    }
  }
  region = "eu-nl"
}


#
# CTS tracker — project-level audit trail with LTS
#
resource "opentelekomcloud_cts_tracker_v3" "this" {
  count = (var.logging.use_lts || var.logging.days != 0) ? 1 : 0

  bucket_name      = var.logging.days == 0 ? null : local.logging_bucket
  file_prefix_name = var.logging.days == 0 ? null : local.logging_prefix
  is_lts_enabled   = var.logging.use_lts
  status           = "enabled"
}
