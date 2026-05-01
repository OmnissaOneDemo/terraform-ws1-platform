output "profiles" {
  description = "Map of managed passcode profile details, keyed by the same keys as var.profiles. Passcode fields reflect the live state returned by UEM after apply — null means the field was not set and UEM is using its default."
  value = {
    for k, v in uem_profile.macos_passcode : k => {
      # Profile identity
      id                    = v.id
      name                  = v.name
      uuid                  = v.uuid
      import_id             = "${v.id}:${v.platform}"
      platform              = v.platform
      profile_context       = v.profile_context
      org_group_id          = v.org_group_id
      assignment_type       = v.assignment_type
      profile_scope         = v.profile_scope
      is_active             = v.is_active
      assigned_smart_groups = try(v.assigned_smart_groups, null)
      excluded_smart_groups = try(v.excluded_smart_groups, null)

      # Passcode policy — null when no passcode block was configured
      passcode = v.passcode == null ? null : {
        require_passcode_on_device           = try(v.passcode.require_passcode_on_device, null)
        allow_simple_value                   = try(v.passcode.allow_simple_value, null)
        require_alphanumeric_value           = try(v.passcode.require_alphanumeric_value, null)
        minimum_passcode_length              = try(v.passcode.minimum_passcode_length, null)
        minimum_number_of_complex_characters = try(v.passcode.minimum_number_of_complex_characters, null)
        maximum_passcode_age                 = try(v.passcode.maximum_passcode_age, null)
        auto_lock                            = try(v.passcode.auto_lock, null)
        grace_period                         = try(v.passcode.grace_period, null)
        max_failed_attempts                  = try(v.passcode.max_failed_attempts, null)
        pin_history                          = try(v.passcode.pin_history, null)
        minutes_until_failed_login_reset     = try(v.passcode.minutes_until_failed_login_reset, null)
      }
    }
  }
}
