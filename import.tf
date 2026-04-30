# -----------------------------------------------------------------------------
# Import Existing Profiles
# -----------------------------------------------------------------------------
# Use this file to import existing Workspace ONE UEM profiles into Terraform
# state. After a successful `terraform apply`, remove (or comment out) the
# import blocks below -- they are one-time use.
#
# Workflow:
#   1. Copy .env.example to .env and fill in UEM credentials.
#   2. Source the env:  set -a && source .env && set +a
#   3. Find the profile ID:  ./scripts/list-profiles.sh --platform AppleOsX
#   4. Uncomment the import block and replace <profile_id> with the real ID.
#   5. Run:  terraform plan   (should show import, no in-place changes)
#   6. Run:  terraform apply
#   7. Delete or comment out the import block.
#   8. Set TF_VAR_passcode_* values for fields you want to manage going forward.
# -----------------------------------------------------------------------------

# import {
#   to = module.security-macOS-passcode[0].uem_profile.macos_passcode
#   id = "209562:AppleOsX"
# }

# import {
#   to = module.security-macOS-gatekeeper[0].uem_profile.macos_gatekeeper["corporate"]
#   id = "219874:AppleOsX"
# }
