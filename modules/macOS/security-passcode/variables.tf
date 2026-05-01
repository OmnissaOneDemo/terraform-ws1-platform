variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "profiles" {
  description = "Map of passcode profiles to manage. Key = logical name used as the Terraform resource key."
  type = map(object({
    name                                 = string
    description                          = optional(string)
    import_id                            = optional(string)       # "<profile_id>:AppleOsX" — null means fresh create
    assignment_type                      = optional(string)       # UEM assignment_type; defaults to "Auto" when null
    assigned_smart_groups                = optional(list(string)) # UEM Smart Group IDs; omit or [] for no assignment via this field
    excluded_smart_groups                = optional(list(string))
    require_passcode_on_device           = optional(bool)
    allow_simple_value                   = optional(bool)
    require_alphanumeric_value           = optional(bool)
    minimum_passcode_length              = optional(number)
    minimum_number_of_complex_characters = optional(string)
    maximum_passcode_age                 = optional(string)
    auto_lock                            = optional(string)
    grace_period                         = optional(number)
    max_failed_attempts                  = optional(number)
    pin_history                          = optional(number)
    minutes_until_failed_login_reset     = optional(number)
  }))
  default = {}
}
