#
# Configurations
#
# variables.tf
variable "projects" {
  type = map(object({
    region      = optional(string, "eu-de")
    description = string
    agencies    = optional(object({
          cce       = optional(bool, true)
          evskms    = optional(bool, true)
          cesagency = optional(bool, true)
        }),
      {})
    obslog_retention = optional(number, 30)
    logging = optional(object({
          basename = optional(string, "root")
          cts_prefix = optional(string, "cts-audit")
          days = optional(number, 30) # set to zero to disable logging
          use_lts = optional(bool, true)
          forward_lts = optional(bool, true)
        }),
      {})
  }))
  validation {
    condition = alltrue([
      for k,v in var.projects: can(regex("^[a-z][a-z0-9_-]*$",k))
    ])
    error_message = "Project keys must be lowercase and start with a letter."
  }
  validation {
    condition = alltrue([
      for k,v in var.projects: contains(["eu-de", "eu-nl"], v.region)
    ])
    error_message = "Project region must be one of: eu-de, eu-nl."
  }
}

variable "domain_id" {
  type = string
  description = "Domain ID of the tenant"
}

variable "logging" {
  type = object({
    basename = optional(string, "log-retention")
    cts_prefix = optional(string, "cts-audit")
    days = optional(number, 30) # Set to zero to disable logging
    use_lts = optional(bool, true)
  })
  default = {}
}
