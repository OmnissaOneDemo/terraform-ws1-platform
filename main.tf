# -----------------------------------------------------------------------------
# Security Modules
# -----------------------------------------------------------------------------

module "security-macOS-passcode" {
  count  = var.include_macos_passcode ? 1 : 0
  source = "./modules/macOS/security-passcode"

  org_group_id = var.uem_org_group_id
  profiles     = var.passcode_profiles

  providers = {
    uem.ws1 = uem.ws1
  }
}

# -----------------------------------------------------------------------------
# Management Modules
# -----------------------------------------------------------------------------

module "management-macOS-custom-settings" {
  count  = var.include_macos_custom_settings == true ? 1 : 0
  source = "./modules/macOS/management-custom-settings"

  org_group_id = var.uem_org_group_id
  profiles     = var.custom_settings_profiles

  providers = {
    uem.ws1 = uem.ws1
  }
}

# -----------------------------------------------------------------------------
# Network Modules
# -----------------------------------------------------------------------------

module "network-macOS-wifi" {
  count  = var.include_macos_wifi == true ? 1 : 0
  source = "./modules/macOS/network-wifi"

  org_group_id     = var.uem_org_group_id
  profile_name     = var.wifi_profile_name
  network_list     = var.wifi_networks
  credentials_list = var.wifi_credentials

  providers = {
    uem.ws1 = uem.ws1
  }
}

# -----------------------------------------------------------------------------
# Security Modules — Disk Encryption
# -----------------------------------------------------------------------------

module "security-macOS-disk-encryption" {
  count  = var.include_macos_disk_encryption == true ? 1 : 0
  source = "./modules/macOS/security-disk-encryption"

  org_group_id = var.uem_org_group_id
  profiles     = var.disk_encryption_profiles

  providers = {
    uem.ws1 = uem.ws1
  }
}

module "security-macOS-gatekeeper" {
  count  = var.include_macos_gatekeeper == true ? 1 : 0
  source = "./modules/macOS/security-gatekeeper"

  org_group_id = var.uem_org_group_id
  profiles     = var.gatekeeper_profiles

  providers = {
    uem.ws1 = uem.ws1
  }
}

# -----------------------------------------------------------------------------
# Credentials Modules
# -----------------------------------------------------------------------------

module "credentials-macOS-certificates" {
  count  = var.include_macos_certificates == true ? 1 : 0
  source = "./modules/macOS/credentials-certificates"

  org_group_id     = var.uem_org_group_id
  profile_name     = var.certificates_profile_name
  credentials_list = var.certificates_list

  providers = {
    uem.ws1 = uem.ws1
  }
}

# -----------------------------------------------------------------------------
# mac os application and assignment Modules
# -----------------------------------------------------------------------------

module "apps-macOS-applications" {
  count    = var.include_macos_apps == true ? 1 : 0
  source   = "./modules/macOS/application"
  mac_apps = var.mac_apps

  providers = {
    uem.ws1 = uem.ws1
  }
}