output "profiles" {
  description = "Map of managed custom settings profile details, keyed by the same keys as var.profiles. Payloads reflect live state from UEM after apply."
  value = {
    for k, v in uem_profile.macos_custom_settings : k => {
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
      description           = v.description
      assigned_smart_groups = try(v.assigned_smart_groups, null)
      excluded_smart_groups = try(v.excluded_smart_groups, null)

      custom_settings_list = v.custom_settings_list == null ? [] : [
        for item in v.custom_settings_list : {
          custom_settings = try(item.custom_settings, null)
        }
      ]
    }
  }
}
