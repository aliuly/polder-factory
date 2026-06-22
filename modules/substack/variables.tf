variable "region" {
  type = string
  description = "Project's region"
  default = "eu-de"
  validation {
    condition = contains(["eu-de", "eu-nl"], var.region)
    error_message = "Region must be eu-de or eu-nl"
  }
}

variable "basename" {
  type = string
  description = "Project's name (without region)"
}

variable "name" {
  type = string
  description = "Project name"
}

variable "bucket_prefix" {
  type = string
  description = "Bucket prefix string"
}

variable "project_id" {
  type = string
  description = "Project ID (used to make bucket names more unique)"
}

variable "obs_key_id" {
  type = string
  description = "KMS encryption key for OBS"
}

variable "logging_bucket" {
  type = string
  description = "Central logging bucket to use (if root basename)"
}
variable "logging" {
  type = object({
          basename = optional(string, "root")
          cts_prefix = optional(string, "cts-audit")
          days = optional(number, 30) # set to zero to disable logging
          use_lts = optional(bool, true)
          forward_lts = optional(bool, true)
        })
  default = {}
  description = "Audit logging configuration"
}
