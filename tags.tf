#
# Pre-defined tags
#
resource "opentelekomcloud_tms_tags_v1" "this" {
  provider = opentelekomcloud.root
  tags {
    key   = "project"
    value = "root"
  }
  tags {
    key   = "environment"
    value = "production"
  }
  tags {
    key   = "environment"
    value = "test"
  }
  tags {
    key   = "environment"
    value = "development"
  }
  tags {
    key   = "environment"
    value = "demo"
  }
  tags {
    key   = "environment"
    value = "none"
  }
  tags {
    key   = "environment"
    value = "common"
  }
  tags {
    key = "managed_using"
    value = "OpenTofu"
  }
}
