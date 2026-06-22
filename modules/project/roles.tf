locals {
  bucket_prefix = "${replace(var.name,"_","--")}--${var.cfg.region}--"
}

resource "opentelekomcloud_identity_role_v3" "obs_admin" {
  # OBS policy for admins
  description = "OBS admin policy for ${var.cfg.region}_${var.name}"
  display_name = "ACME-obs-${var.cfg.region}_${var.name}_admins"
  display_layer = "domain"
  statement {
    effect = "Allow"
    action = [
      "obs:*:listAllMyBuckets",
    ]
  }
  statement {
    effect = "Allow"
    action = [
      "obs:bucket:*",
      "obs:object:*",
    ]
    resource = [
       "OBS:*:*:bucket:${local.bucket_prefix}*",
       "OBS:*:*:object:${local.bucket_prefix}*",
    ]
  }
}

resource "opentelekomcloud_identity_role_v3" "obs_guest" {
  # OBS Policy for guests
  description = "OBS Guest policy for ${var.cfg.region}_${var.name}"
  display_name = "ACME-obs-${var.cfg.region}_${var.name}_guests"
  display_layer = "domain"
  statement {
    effect = "Allow"
    action = [
      "obs:*:listAllMyBuckets",
    ]
  }
  statement {
    effect = "Allow"
    action = [
      "obs:*:list*",
      "obs:*:get*",
      "obs:*:head*",
    ]
    resource = [
      "OBS:*:*:bucket:${local.bucket_prefix}*",
      "OBS:*:*:object:${local.bucket_prefix}*",
    ]
  }
}

resource "opentelekomcloud_identity_role_v3" "obslog" {
  # OBS Policy for guests
  description = "OBS log-writer policy for ${var.cfg.region}_${var.name}"
  display_name = "ACME-obs-${var.cfg.region}_${var.name}_logwriter"
  display_layer = "domain"
  statement {
    effect = "Allow"
    action = [
      "obs:object:PutObject",
      "obs:bucket:GetEncryptionConfiguration",
      "obs:bucket:*",
      "obs:object:*",
    ]
    resource = [
      "OBS:*:*:bucket:${local.bucket_prefix}*",
      "OBS:*:*:object:${local.bucket_prefix}*",
    ]
  }
}

resource "opentelekomcloud_identity_role_v3" "obs_kms" {
  description   = "KMS policy for ${var.cfg.region}_${var.name} OBS key"
  display_name  = "ACM-kms-${var.cfg.region}_${var.name}_obskey"
  display_layer = "project"

  statement {
    effect = "Allow"
    action = [
      "kms:cmk:list",
      "kms:cmk:get"
    ]
  }
  statement {
    effect = "Allow"
    resource = [
      "KMS:*:*:KeyId:${opentelekomcloud_kms_key_v1.obskey.id}"
    ]
    action = [
      "kms:cmk:generate",
      "kms:dek:create",
      "kms:cmk:crypto",
      "kms:dek:crypto"
    ]
  }
}


