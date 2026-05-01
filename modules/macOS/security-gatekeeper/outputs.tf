output "profiles" {
  description = "Map of managed macOS Security & Privacy (Gatekeeper) profile details, keyed by the same keys as var.profiles. Gatekeeper fields reflect the live state returned by UEM after apply — null means the field was not set and UEM is using its default."
  value = {
    for k, v in uem_profile.macos_gatekeeper : k => {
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

      # Gatekeeper (Security & Privacy) policy — null when no fields were configured
      gatekeeper = v.gatekeeper == null ? null : {
        allow_auto_unlock                = try(v.gatekeeper.allow_auto_unlock, null)
        allow_fingerprint_for_unlock     = try(v.gatekeeper.allow_fingerprint_for_unlock, null)
        allow_handoff                    = try(v.gatekeeper.allow_handoff, null)
        allow_screen_capture             = try(v.gatekeeper.allow_screen_capture, null)
        enable_app_software_update_delay = try(v.gatekeeper.enable_app_software_update_delay, null)
        enable_software_update_delay     = try(v.gatekeeper.enable_software_update_delay, null)
        enforced_software_update_delay   = try(v.gatekeeper.enforced_software_update_delay, null)
      }
    }
  }
}
