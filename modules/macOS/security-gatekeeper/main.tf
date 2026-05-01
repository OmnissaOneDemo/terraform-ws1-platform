terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

resource "uem_profile" "macos_gatekeeper" {
  for_each = var.profiles

  name                  = each.value.name
  description           = each.value.description
  platform              = "AppleOsX"
  org_group_id          = var.org_group_id
  assignment_type       = coalesce(each.value.assignment_type, "Auto")
  profile_scope         = "Production"
  is_active             = true
  assigned_smart_groups = length(coalesce(try(each.value.assigned_smart_groups, null), [])) > 0 ? coalesce(try(each.value.assigned_smart_groups, null), []) : null
  excluded_smart_groups = length(coalesce(try(each.value.excluded_smart_groups, null), [])) > 0 ? coalesce(try(each.value.excluded_smart_groups, null), []) : null

  gatekeeper = anytrue([
    each.value.allow_auto_unlock != null,
    each.value.allow_fingerprint_for_unlock != null,
    each.value.allow_handoff != null,
    each.value.allow_screen_capture != null,
    each.value.enable_app_software_update_delay != null,
    each.value.enable_software_update_delay != null,
    each.value.enforced_software_update_delay != null,
    ]) ? {
    allow_auto_unlock                = each.value.allow_auto_unlock
    allow_fingerprint_for_unlock     = each.value.allow_fingerprint_for_unlock
    allow_handoff                    = each.value.allow_handoff
    allow_screen_capture             = each.value.allow_screen_capture
    enable_app_software_update_delay = each.value.enable_app_software_update_delay
    enable_software_update_delay     = each.value.enable_software_update_delay
    enforced_software_update_delay   = each.value.enforced_software_update_delay
  } : null
}
