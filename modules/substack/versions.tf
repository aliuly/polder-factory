terraform {
  required_providers {
    opentelekomcloud = {
      source = "opentelekomcloud/opentelekomcloud"
      configuration_aliases = [
      	opentelekomcloud,
      	opentelekomcloud.top_level
      ]
    }
  }
}
