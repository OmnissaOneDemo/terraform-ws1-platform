variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "profiles" {
  description = "Map of custom settings profiles to manage. Key = logical name used as the Terraform resource key."
  type = map(object({
    name                  = string
    import_id             = optional(string) # "<profile_id>:AppleOsX" — null means fresh create
    assignment_type       = optional(string) # UEM assignment_type; defaults to "Auto" when null
    description           = optional(string)
    assigned_smart_groups = optional(list(string)) # UEM Smart Group IDs; omit or [] for no assignment via this field
    excluded_smart_groups = optional(list(string))
    custom_settings_list = optional(list(object({
      # Provide EITHER custom_settings (inline XML/plist string) OR
      # custom_settings_file (path to a .plist/.xml file, resolved relative
      # to this module directory). Exactly one must be set per entry.
      custom_settings      = optional(string)
      custom_settings_file = optional(string)
    })), [])
  }))
  default = {}

  validation {
    condition = alltrue([
      for p in values(var.profiles) : alltrue([
        for item in coalesce(p.custom_settings_list, []) :
        (item.custom_settings != null) != (item.custom_settings_file != null)
      ])
    ])
    error_message = "Each custom_settings_list entry must set exactly one of custom_settings or custom_settings_file."
  }
}
