# -----------------------------------------------------------------------------
# security-macOS-passcode
# -----------------------------------------------------------------------------

output "passcode_profiles" {
  description = "Details of all managed macOS passcode profiles, keyed by profile key"
  value       = var.include_macos_passcode ? module.security-macOS-passcode[0].profiles : {}
}

# -----------------------------------------------------------------------------
# management-macOS-custom-settings
# -----------------------------------------------------------------------------

output "custom_settings_profiles" {
  description = "Details of all managed macOS custom settings profiles, keyed by profile key"
  value       = var.include_macos_custom_settings ? module.management-macOS-custom-settings[0].profiles : {}
}

# -----------------------------------------------------------------------------
# network-macOS-wifi
# -----------------------------------------------------------------------------

output "wifi_profile_id" {
  description = "Profile ID of the macOS Wi-Fi profile"
  value       = var.include_macos_wifi ? module.network-macOS-wifi[0].profile_id : null
}

output "wifi_profile_uuid" {
  description = "Profile UUID of the macOS Wi-Fi profile"
  value       = var.include_macos_wifi ? module.network-macOS-wifi[0].profile_uuid : null
}

output "wifi_profile_details" {
  description = "Full details of the macOS Wi-Fi profile"
  value       = var.include_macos_wifi ? module.network-macOS-wifi[0].profile_details : null
}

# -----------------------------------------------------------------------------
# security-macOS-disk-encryption
# -----------------------------------------------------------------------------

output "disk_encryption_profiles" {
  description = "Details of all managed macOS disk encryption profiles, keyed by profile key"
  value       = var.include_macos_disk_encryption ? module.security-macOS-disk-encryption[0].profiles : {}
}

# -----------------------------------------------------------------------------
# security-macOS-gatekeeper
# -----------------------------------------------------------------------------

output "gatekeeper_profiles" {
  description = "Details of all managed macOS Security & Privacy (Gatekeeper) profiles, keyed by profile key"
  value       = var.include_macos_gatekeeper ? module.security-macOS-gatekeeper[0].profiles : {}
}

# -----------------------------------------------------------------------------
# credentials-macOS-certificates
# -----------------------------------------------------------------------------

output "certificates_profile_id" {
  description = "Profile ID of the macOS certificates profile"
  value       = var.include_macos_certificates ? module.credentials-macOS-certificates[0].profile_id : null
}

output "certificates_profile_uuid" {
  description = "Profile UUID of the macOS certificates profile"
  value       = var.include_macos_certificates ? module.credentials-macOS-certificates[0].profile_uuid : null
}

output "certificates_profile_details" {
  description = "Full details of the macOS certificates profile"
  value       = var.include_macos_certificates ? module.credentials-macOS-certificates[0].profile_details : null
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: macOS applications and assignment
# -----------------------------------------------------------------------------
output "mac_applications" {
  description = "All created mac applications"
  value       = var.include_macos_apps ? module.apps-macOS-applications[0].mac_applications : {}
}

output "application_assignments" {
  description = "Assignments mapped to applications"
  value       = var.include_macos_apps ? module.apps-macOS-applications[0].application_assignments : {}
}
