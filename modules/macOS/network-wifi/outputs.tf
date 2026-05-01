output "profiles" {
  description = "Map of managed Wi-Fi profile details, keyed by the same keys as var.profiles. Fields reflect the live state returned by UEM after apply — null means the field was not set and UEM is using its default."
  value = {
    for k, v in uem_profile.macos_wifi : k => {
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
      description           = v.description
      assigned_smart_groups = try(v.assigned_smart_groups, null)
      excluded_smart_groups = try(v.excluded_smart_groups, null)

      # Wi-Fi payloads — null when nothing was configured / UEM returned nothing
      network_list     = v.network_list
      credentials_list = v.credentials_list
    }
  }
  sensitive = true # credentials_list may contain certificate payloads/passwords
}
