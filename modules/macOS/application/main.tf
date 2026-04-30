terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
        version = ">= 0.1.0"
    }
  }
}

resource "uem_mac_application" "apps" {
  for_each = var.mac_apps

  org_group_id    = each.value.org_group_id
  dmg_file_path   = each.value.dmg_file_path
  plist_file_path = each.value.plist_file_path
  app_version     = each.value.app_version
}


resource "uem_application_assignment" "assignments" {
  for_each = var.mac_apps

  application_uuid = uem_mac_application.apps[each.key].uuid

  excluded_smart_groups = each.value.assignment.excluded_smart_groups
  assignments           = each.value.assignment.assignments
}