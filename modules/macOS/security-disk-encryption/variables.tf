variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "profiles" {
  description = "Map of disk encryption (FileVault 2) profiles to manage. Key = logical name used as the Terraform resource key."
  type = map(object({
    name        = string
    import_id   = optional(string) # "<profile_id>:AppleOsX" — null means fresh create
    assignment_type = optional(string) # UEM assignment_type; defaults to "Auto" when null
    description = optional(string, "Enforces FileVault 2 disk encryption on macOS devices")
    assigned_smart_groups                = optional(list(string)) # UEM Smart Group IDs; omit or [] for no assignment via this field
    excluded_smart_groups                = optional(list(string))

    # AirWatch enforcement / recovery key escrow / notifications
    airwatch = optional(object({
      store_key                                         = optional(bool)
      rotate_key_after                                  = optional(number)
      use_intelligent_hub                               = optional(bool)
      notify_user_for_encryption                        = optional(bool)
      encryption_notification_title                     = optional(string)
      encryption_notification_message                   = optional(string)
      encryption_max_notify_attempts                    = optional(number)
      encryption_notification_retry_interval_in_hours   = optional(number)
      encryption_action_after_last_notification         = optional(number)
      enable_recovery_key                               = optional(bool)
      recovery_key_notification_title                   = optional(string)
      recovery_key_notification_message                 = optional(string)
      recovery_key_notification_retry_interval_in_hours = optional(number)
      recovery_key_prompt_title                         = optional(string)
      recovery_key_prompt_message                       = optional(string)
      recovery_key_success_title                        = optional(string)
      recovery_key_success_message                      = optional(string)
      recovery_key_error_title                          = optional(string)
      recovery_key_error_message                        = optional(string)
      recovery_key_max_failure_count                    = optional(number)
    }))

    # FileVault 2 behavior
    filevault2 = optional(object({
      enable                           = optional(bool)
      show_recovery_key                = optional(bool)
      recovery_type                    = optional(number)
      filevault_enterprise_certificate = optional(string)
      filevault_user                   = optional(number)
      username                         = optional(string)
      prompt_to_enable_filevault_at    = optional(number)
      number_of_times_user_can_bypass  = optional(number)
    }))

    # MCX standby key destruction
    mcx = optional(object({
      destroy_fv_key_on_standby = optional(bool)
    }))
  }))
  default = {}
}
