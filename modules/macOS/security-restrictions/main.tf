terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

resource "uem_profile" "macos_restrictions" {
  for_each = var.profiles

  name            = each.value.name
  description     = each.value.description
  platform        = "AppleOsX"
  org_group_id    = var.org_group_id
  assignment_type = coalesce(each.value.assignment_type, "Auto")
  profile_scope   = "Production"
  is_active       = true
  assigned_smart_groups = length(coalesce(try(each.value.assigned_smart_groups, null), [])) > 0 ? coalesce(try(each.value.assigned_smart_groups, null), []) : null
  excluded_smart_groups = length(coalesce(try(each.value.excluded_smart_groups, null), [])) > 0 ? coalesce(try(each.value.excluded_smart_groups, null), []) : null

  restrictions = anytrue([
    each.value.applications != null,
    each.value.desktop != null,
    each.value.functionality != null,
    each.value.media != null,
    each.value.preferences != null,
    each.value.sharing != null,
    each.value.widgets != null,
    ]) ? {
    applications  = each.value.applications
    desktop       = each.value.desktop
    functionality = each.value.functionality
    media         = each.value.media
    preferences   = each.value.preferences
    sharing       = each.value.sharing
    widgets       = each.value.widgets
  } : null
}
