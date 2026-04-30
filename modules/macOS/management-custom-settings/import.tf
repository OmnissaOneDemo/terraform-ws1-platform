# -----------------------------------------------------------------------------
# management-macOS-custom-settings (map of profiles — import blocks live in root)
# -----------------------------------------------------------------------------
# Requires BOTH:
#   - include_macos_custom_settings = true (otherwise module.management-macOS-
#     custom-settings[0] does not exist and for_each below is empty), AND
#   - import_id = "<numeric_id>:AppleOsX" on each map entry to import.
# Run terraform plan from the repo root (not from modules/...).
# After a successful import, plan will not show import again for that address.
# -----------------------------------------------------------------------------

import {
  for_each = { for k, v in var.profiles : k => v if v.import_id != null }
  to       = uem_profile.macos_custom_settings[each.key]
  id       = each.value.import_id
}
