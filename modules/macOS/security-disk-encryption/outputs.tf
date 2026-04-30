output "profiles" {
  description = "Map of managed disk encryption profile details, keyed by the same keys as var.profiles. Fields reflect the live state returned by UEM after apply — null means the field was not set and UEM is using its default."
  value = {
    for k, v in uem_profile.macos_disk_encryption : k => {
      # Profile identity
      id              = v.id
      name            = v.name
      uuid            = v.uuid
      import_id       = "${v.id}:${v.platform}"
      platform        = v.platform
      profile_context = v.profile_context
      org_group_id    = v.org_group_id
      assignment_type = v.assignment_type
      profile_scope   = v.profile_scope
      is_active       = v.is_active
      description     = v.description
      assigned_smart_groups = try(v.assigned_smart_groups, null)
      excluded_smart_groups = try(v.excluded_smart_groups, null)

      # Disk encryption payload — null when no disk_encryption block was configured
      disk_encryption = v.disk_encryption == null ? null : {
        airwatch = try(v.disk_encryption.airwatch, null) == null ? null : {
          store_key                                         = try(v.disk_encryption.airwatch.store_key, null)
          rotate_key_after                                  = try(v.disk_encryption.airwatch.rotate_key_after, null)
          use_intelligent_hub                               = try(v.disk_encryption.airwatch.use_intelligent_hub, null)
          notify_user_for_encryption                        = try(v.disk_encryption.airwatch.notify_user_for_encryption, null)
          encryption_notification_title                     = try(v.disk_encryption.airwatch.encryption_notification_title, null)
          encryption_notification_message                   = try(v.disk_encryption.airwatch.encryption_notification_message, null)
          encryption_max_notify_attempts                    = try(v.disk_encryption.airwatch.encryption_max_notify_attempts, null)
          encryption_notification_retry_interval_in_hours   = try(v.disk_encryption.airwatch.encryption_notification_retry_interval_in_hours, null)
          encryption_action_after_last_notification         = try(v.disk_encryption.airwatch.encryption_action_after_last_notification, null)
          enable_recovery_key                               = try(v.disk_encryption.airwatch.enable_recovery_key, null)
          recovery_key_notification_title                   = try(v.disk_encryption.airwatch.recovery_key_notification_title, null)
          recovery_key_notification_message                 = try(v.disk_encryption.airwatch.recovery_key_notification_message, null)
          recovery_key_notification_retry_interval_in_hours = try(v.disk_encryption.airwatch.recovery_key_notification_retry_interval_in_hours, null)
          recovery_key_prompt_title                         = try(v.disk_encryption.airwatch.recovery_key_prompt_title, null)
          recovery_key_prompt_message                       = try(v.disk_encryption.airwatch.recovery_key_prompt_message, null)
          recovery_key_success_title                        = try(v.disk_encryption.airwatch.recovery_key_success_title, null)
          recovery_key_success_message                      = try(v.disk_encryption.airwatch.recovery_key_success_message, null)
          recovery_key_error_title                          = try(v.disk_encryption.airwatch.recovery_key_error_title, null)
          recovery_key_error_message                        = try(v.disk_encryption.airwatch.recovery_key_error_message, null)
          recovery_key_max_failure_count                    = try(v.disk_encryption.airwatch.recovery_key_max_failure_count, null)
        }

        filevault2 = try(v.disk_encryption.filevault2, null) == null ? null : {
          enable                           = try(v.disk_encryption.filevault2.enable, null)
          show_recovery_key                = try(v.disk_encryption.filevault2.show_recovery_key, null)
          recovery_type                    = try(v.disk_encryption.filevault2.recovery_type, null)
          filevault_enterprise_certificate = try(v.disk_encryption.filevault2.filevault_enterprise_certificate, null)
          filevault_user                   = try(v.disk_encryption.filevault2.filevault_user, null)
          username                         = try(v.disk_encryption.filevault2.username, null)
          prompt_to_enable_filevault_at    = try(v.disk_encryption.filevault2.prompt_to_enable_filevault_at, null)
          number_of_times_user_can_bypass  = try(v.disk_encryption.filevault2.number_of_times_user_can_bypass, null)
        }

        mcx = try(v.disk_encryption.mcx, null) == null ? null : {
          destroy_fv_key_on_standby = try(v.disk_encryption.mcx.destroy_fv_key_on_standby, null)
        }
      }
    }
  }
}
