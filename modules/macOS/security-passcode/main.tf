terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

resource "uem_profile" "macos_passcode" {
  for_each = var.profiles

  name                  = each.value.name
  description           = "Enforces passcode requirements on macOS devices"
  platform              = "AppleOsX"
  org_group_id          = var.org_group_id
  assignment_type       = coalesce(each.value.assignment_type, "Auto")
  profile_scope         = "Production"
  is_active             = true
  assigned_smart_groups = length(coalesce(try(each.value.assigned_smart_groups, null), [])) > 0 ? coalesce(try(each.value.assigned_smart_groups, null), []) : null
  excluded_smart_groups = length(coalesce(try(each.value.excluded_smart_groups, null), [])) > 0 ? coalesce(try(each.value.excluded_smart_groups, null), []) : null

  passcode = anytrue([
    each.value.require_passcode_on_device != null,
    each.value.allow_simple_value != null,
    each.value.require_alphanumeric_value != null,
    each.value.minimum_passcode_length != null,
    each.value.minimum_number_of_complex_characters != null,
    each.value.maximum_passcode_age != null,
    each.value.auto_lock != null,
    each.value.grace_period != null,
    each.value.max_failed_attempts != null,
    each.value.pin_history != null,
    each.value.minutes_until_failed_login_reset != null,
    ]) ? {
    require_passcode_on_device           = each.value.require_passcode_on_device
    allow_simple_value                   = each.value.allow_simple_value
    require_alphanumeric_value           = each.value.require_alphanumeric_value
    minimum_passcode_length              = each.value.minimum_passcode_length
    minimum_number_of_complex_characters = each.value.minimum_number_of_complex_characters
    maximum_passcode_age                 = each.value.maximum_passcode_age
    auto_lock                            = each.value.auto_lock
    grace_period                         = each.value.grace_period
    max_failed_attempts                  = each.value.max_failed_attempts
    pin_history                          = each.value.pin_history
    minutes_until_failed_login_reset     = each.value.minutes_until_failed_login_reset
  } : null
}
