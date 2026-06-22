#
# Create logging stuff
#
resource "opentelekomcloud_obs_bucket" "eu_nl_bucket_retention" {
  count = var.logging.days == 0 ? 0 : 1
  provider = opentelekomcloud.eu_nl
  bucket = "eu-nl--${var.logging.basename}--${var.domain_id}"
  acl = "private"
  tags = local.common_tags

  lifecycle_rule {
    name    = "expire-old-logs"
    enabled = true
    expiration {
      days = var.logging.days
    }
  }
  region = "eu-nl"
}

resource "opentelekomcloud_cts_tracker_v3" "eu_nl_system_tracker" {
  count = (var.logging.use_lts && var.logging.days != 0) ? 1 : 0
  provider = opentelekomcloud.eu_nl
  status         = "enabled"
  is_lts_enabled = var.logging.use_lts
  bucket_name      = var.logging.days == 0 ? null : opentelekomcloud_obs_bucket.eu_nl_bucket_retention[0].bucket
  file_prefix_name = var.logging.days == 0 ? null : var.logging.cts_prefix
}

resource "opentelekomcloud_obs_bucket" "eu_de_bucket_retention" {
  count = var.logging.days == 0 ? 0 : 1
  provider = opentelekomcloud.eu_de
  bucket = "eu-de--${var.logging.basename}--${var.domain_id}"
  acl = "private"
  tags = local.common_tags

  lifecycle_rule {
    name    = "expire-old-logs"
    enabled = true
    expiration {
      days = var.logging.days
    }
  }
  region = "eu-de"
}

resource "opentelekomcloud_cts_tracker_v3" "eu_de_system_tracker" {
  count = (var.logging.use_lts && var.logging.days != 0) ? 1 : 0
  provider = opentelekomcloud.eu_de
  status         = "enabled"
  is_lts_enabled = var.logging.use_lts
  bucket_name      = var.logging.days == 0 ? null : opentelekomcloud_obs_bucket.eu_de_bucket_retention[0].bucket
  file_prefix_name = var.logging.days == 0 ? null : var.logging.cts_prefix
}
