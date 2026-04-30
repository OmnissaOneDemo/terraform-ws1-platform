# Set import_id = "<profile_id>:AppleOsX" on a profile entry to adopt an existing
# UEM profile into Terraform state. Profiles without import_id are created fresh.
# The import block is a no-op once the resource is already in state — no manual
# comment-out/comment-in cycle is required.
#
# Find existing profile IDs:  ../../../scripts/list-profiles.sh --platform AppleOsX

import {
  for_each = { for k, v in var.profiles : k => v if v.import_id != null }
  to       = uem_profile.macos_disk_encryption[each.key]
  id       = each.value.import_id
}
