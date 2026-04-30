terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

resource "uem_profile" "macos_disk_encryption" {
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

  disk_encryption = anytrue([
    each.value.airwatch != null,
    each.value.filevault2 != null,
    each.value.mcx != null,
    ]) ? {
    airwatch   = each.value.airwatch
    filevault2 = each.value.filevault2
    mcx        = each.value.mcx
  } : null
}
