terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

resource "uem_profile" "macos_custom_settings" {
  for_each = var.profiles

  name                  = each.value.name
  description           = try(each.value.description, null)
  platform              = "AppleOsX"
  org_group_id          = var.org_group_id
  assignment_type       = coalesce(each.value.assignment_type, "Auto")
  profile_scope         = "Production"
  is_active             = true
  assigned_smart_groups = length(coalesce(try(each.value.assigned_smart_groups, null), [])) > 0 ? coalesce(try(each.value.assigned_smart_groups, null), []) : null
  excluded_smart_groups = length(coalesce(try(each.value.excluded_smart_groups, null), [])) > 0 ? coalesce(try(each.value.excluded_smart_groups, null), []) : null

  custom_settings_list = length(coalesce(each.value.custom_settings_list, [])) > 0 ? [
    for item in each.value.custom_settings_list : {
      custom_settings = coalesce(
        item.custom_settings,
        item.custom_settings_file != null ? file("${path.module}/${item.custom_settings_file}") : null,
      )
    }
  ] : null
}
