terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

locals {
  # var.wifi_passwords is sensitive; the *values* are secrets but the *keys*
  # are not. Declassify the key set so the membership test below doesn't
  # taint every profile's network_list as sensitive — otherwise unrelated
  # profiles plan as in-place updates with "value is unchanged" sensitivity
  # marking diffs.
  wifi_password_keys = nonsensitive(keys(var.wifi_passwords))
  cert_password_keys = nonsensitive(keys(var.cert_passwords))
  pfx_file_keys      = keys(var.pfx_files)

  # Inject sidecar secrets / binary blobs into the right list entry so users
  # can keep them out of tfvars and shell history:
  #   - var.wifi_passwords  -> network_list[0].password
  #   - var.pfx_files       -> credentials_list[0].certificate_payload (filebase64)
  #   - var.cert_passwords  -> credentials_list[0].certificate_password
  # Membership tests use nonsensitive(keys(...)) for the sensitive maps so
  # the conditional doesn't taint unrelated profiles with sensitive markers
  # (which would otherwise produce phantom "value is unchanged" diffs).
  profiles_resolved = {
    for k, p in var.profiles : k => merge(p, {
      network_list = [
        for i, n in p.network_list :
        i == 0 && contains(local.wifi_password_keys, k)
        ? merge(n, { password = var.wifi_passwords[k] })
        : n
      ]
      credentials_list = [
        for i, c in p.credentials_list :
        i == 0 ? merge(c,
          contains(local.pfx_file_keys, k) ? { certificate_payload = filebase64(var.pfx_files[k]) } : {},
          contains(local.cert_password_keys, k) ? { certificate_password = var.cert_passwords[k] } : {},
        ) : c
      ]
    })
  }
}

resource "uem_profile" "macos_wifi" {
  for_each = local.profiles_resolved

  name                  = each.value.name
  description           = each.value.description
  platform              = "AppleOsX"
  org_group_id          = var.org_group_id
  assignment_type       = coalesce(each.value.assignment_type, "Auto")
  profile_scope         = "Production"
  is_active             = true
  assigned_smart_groups = length(coalesce(try(each.value.assigned_smart_groups, null), [])) > 0 ? coalesce(try(each.value.assigned_smart_groups, null), []) : null
  excluded_smart_groups = length(coalesce(try(each.value.excluded_smart_groups, null), [])) > 0 ? coalesce(try(each.value.excluded_smart_groups, null), []) : null

  # Pass null (not []) when nothing is specified so an imported profile's
  # existing networks/credentials don't show drift.
  network_list     = length(each.value.network_list) > 0 ? each.value.network_list : null
  credentials_list = length(each.value.credentials_list) > 0 ? each.value.credentials_list : null
}
