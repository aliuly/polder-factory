#
# Common buckets
#
resource "opentelekomcloud_obs_bucket" "tfstate" {
  bucket = "${local.bucket_prefix}tfstate-${opentelekomcloud_identity_project_v3.this.id}"
  acl = "private"
  tags = local.common_tags
  # versioning = true
  server_side_encryption {
    algorithm  = "kms"
    kms_key_id = opentelekomcloud_kms_key_v1.obskey.id
  }
  region = "${var.cfg.region}"
}

# Create a sample backend.hcl
resource "opentelekomcloud_obs_bucket_object" "hcl_config" {
  bucket       = opentelekomcloud_obs_bucket.tfstate.id
  key          = "backend.hcl"
  content_type = "text/x-hcl"

  # The indentation inside the <<-EOT is stripped cleanly in the output file
  content = <<-EOT
    #
    # Configured S3 backend
    #
    bucket                      = "${opentelekomcloud_obs_bucket.tfstate.bucket}"
    region                      = "${var.cfg.region}"
    endpoint                    = "https://obs.${var.cfg.region}.otc.t-systems.com"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    use_path_style              = true
    use_lockfile                = true
    # key = ???
  EOT
}

resource "opentelekomcloud_obs_bucket" "obslogs" {
  bucket = "${local.bucket_prefix}obslogs-${opentelekomcloud_identity_project_v3.this.id}"
  acl = "log-delivery-write"
  tags = local.common_tags
  region = "${var.cfg.region}"

  # ── Auto-cleanup logs older than 90 days ──────────────────────────────────
  lifecycle_rule {
    name    = "expire-old-logs"
    enabled = true
    expiration {
      days = var.cfg.obslog_retention
    }
  }

  # We can't enable encryption if we are collecting logs!
}

#
# Test bucket
#
resource "opentelekomcloud_obs_bucket" "demo" {
  bucket = "${local.bucket_prefix}demo"
  acl = "public-read"
  tags = local.common_tags
  # versioning = true
  region = "${var.cfg.region}"
  logging {
    target_bucket = opentelekomcloud_obs_bucket.obslogs.bucket
    target_prefix = "logs/"
  }
}

resource "opentelekomcloud_obs_bucket_object" "helloworld" {
  bucket       = opentelekomcloud_obs_bucket.demo.bucket
  key          = "helloworld.html"
  content_type = "text/html"
  acl = "public-read"

  # The indentation inside the <<-EOT is stripped cleanly in the output file
  content = <<-EOT
    <html>
     <head>
      <title>Hello World</title>
     </head>
     <body>
       Hello World
     </body>
    </html>
  EOT
}

