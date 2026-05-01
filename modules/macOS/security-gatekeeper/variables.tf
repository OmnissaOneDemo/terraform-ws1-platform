variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "profiles" {
  description = <<-EOT
    Map of macOS Security & Privacy (Gatekeeper) profiles to manage. Key =
    logical name used as the Terraform resource key.

    Set import_id = "<profile_id>:AppleOsX" to adopt an existing UEM profile
    into state on the first apply. All policy fields are optional; omit a
    field to leave the UEM default in place.
  EOT
  type = map(object({
    name                             = string
    import_id                        = optional(string)       # "<profile_id>:AppleOsX"
    assignment_type                  = optional(string)       # UEM assignment_type; defaults to "Auto" when null
    assigned_smart_groups            = optional(list(string)) # UEM Smart Group IDs; omit or [] for no assignment via this field
    excluded_smart_groups            = optional(list(string))
    description                      = optional(string)
    allow_auto_unlock                = optional(bool)
    allow_fingerprint_for_unlock     = optional(bool)
    allow_handoff                    = optional(bool)
    allow_screen_capture             = optional(bool)
    enable_app_software_update_delay = optional(bool)
    enable_software_update_delay     = optional(bool)
    enforced_software_update_delay   = optional(number)
  }))
  default = {}
}
