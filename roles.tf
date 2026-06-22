

#
# Create roles
#
resource "opentelekomcloud_identity_role_v3" "ops_role" {
  provider = opentelekomcloud.root
  # This role allows you review VMs, check its image, stop, start, reboot
  description   = "Operator role (view/change VM state, list images)"
  display_name  = "ACME-vm_ops"
  display_layer = "project"
  statement {
    effect    = "Allow"
    action    = [
      "ecs:*:get*",
      "ecs:*:list*",
      "ecs:*:stop*",
      "ecs:*:start*",
      "ecs:*:reboot*",
      "ims:*:list",
      "ims:*:get",
    ]
  }
}

resource "opentelekomcloud_identity_role_v3" "prjadm_role" {
  provider = opentelekomcloud.root
  # This is like a Tenant Administrator but without OBS
  description = "Project Administrator role (no IAM nor OBS)"
  display_name = "ACME-Project_Administrator"
  display_layer = "project"
  statement {
    effect = "Allow"
    action = [
      "*:*:*"
    ]
    condition = <<EOF
    {
      "StringNotEqualsIgnoreCase": {
          "g:ServiceName": [
              "iam",
              "obs"
          ]
      }
    }
    EOF
  }
}

resource "opentelekomcloud_identity_role_v3" "prjguest_role" {
  provider = opentelekomcloud.root
  # This is like a Tenant Administrator but without OBS
  description = "Project Guest role (no IAM nor OBS)"
  display_name = "ACME-Project_Guest"
  display_layer = "project"
  statement {
    effect = "Allow"
    action = [
      "*:*:get*",
      "*:*:list*",
      "*:*:head*",
    ]
    condition = <<EOF
    {
      "StringNotEqualsIgnoreCase": {
          "g:ServiceName": [
              "iam",
              "obs"
          ]
      }
    }
    EOF
  }
}
