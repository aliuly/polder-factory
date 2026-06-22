#
# Inputs
#
variable "cfg" {
  type = object({
    region      = optional(string, "eu-de")
    description = string
    agencies    = optional(object({
        cce       = optional(bool, true)
        evskms    = optional(bool, true)
        cesagency = optional(bool, true)
      }),
      {})
    obslog_retention = optional(number, 90)
  })
  validation {
    condition = contains(["eu-de", "eu-nl"], var.cfg.region)
    error_message = "region must be one of: eu-de, eu-nl."
  }
}

variable "name" {
  type = string
  description = "Project's name (without region)"
  default = "demo1"
  validation {
    condition = can(regex("^[a-z][a-z0-9_-]*$",var.name))
    error_message = "Name must be lowercase and start with a letter."
  }
}

variable "domain_id" {
  type = string
  description = "Domain ID of the tenant"
}

variable "custom_role_ids" {
  type = object({
  	ops = string
  	adm = string
  	guest = string
  })
  description = "Common Roles IDs"
}
