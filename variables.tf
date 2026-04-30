# -----------------------------------------------------------------------------
# UEM Connection
# -----------------------------------------------------------------------------

variable "uem_instance_url" {
  description = "Workspace ONE UEM instance URL (e.g. https://cn1506.awmdm.com)"
  type        = string
}

variable "uem_tenant_code" {
  description = "Workspace ONE UEM tenant API key"
  type        = string
  sensitive   = true
}

variable "uem_auth_method" {
  description = "Authentication method: 'basic' or 'oauth2'"
  type        = string
  default     = "basic"

  validation {
    condition     = contains(["basic", "oauth2"], var.uem_auth_method)
    error_message = "auth_method must be 'basic' or 'oauth2'."
  }
}

variable "uem_username" {
  description = "Username for basic auth"
  type        = string
  default     = ""
}

variable "uem_password" {
  description = "Password for basic auth"
  type        = string
  default     = ""
  sensitive   = true
}

variable "uem_client_id" {
  description = "OAuth2 client ID"
  type        = string
  default     = ""
}

variable "uem_client_secret" {
  description = "OAuth2 client secret"
  type        = string
  default     = ""
  sensitive   = true
}

variable "uem_oauth2_token_url" {
  description = "OAuth2 token endpoint URL"
  type        = string
  default     = "https://na.uemauth.workspaceone.com/connect/token"
}

variable "uem_org_group_id" {
  description = "Organization group ID in UEM to assign profiles to"
  type        = string
}

# -----------------------------------------------------------------------------
# Feature Toggles
# -----------------------------------------------------------------------------

variable "include_macos_passcode" {
  description = "Enable the security-macOS-passcode module"
  type        = bool
  default     = false
}

variable "include_macos_custom_settings" {
  description = <<-EOT
    Enable the management-macOS-custom-settings module. Must be true whenever
    var.custom_settings_profiles is non-empty — otherwise the module is not
    instantiated, root import.tf has nothing to target, and terraform plan will
    not show imports even if import_id is set on profile entries.
  EOT
  type        = bool
  default     = false
}

variable "include_macos_wifi" {
  description = "Enable the network-macOS-wifi module"
  type        = bool
  default     = false
}

variable "include_macos_disk_encryption" {
  description = "Enable the security-macOS-disk-encryption module"
  type        = bool
  default     = false
}

variable "include_macos_gatekeeper" {
  description = "Enable the security-macOS-gatekeeper module"
  type        = bool
  default     = false
}

variable "include_macos_certificates" {
  description = "Enable the credentials-macOS-certificates module"
  type        = bool
  default     = false
}

variable "include_macos_apps" {
  description = "Enable the application-macOS module"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: security-macOS-passcode
# -----------------------------------------------------------------------------

variable "passcode_profiles" {
  description = <<-EOT
    Map of macOS passcode profiles to manage, keyed by a logical name that
    becomes the Terraform resource key (e.g. "corporate", "kiosk").

    Set import_id = "<profile_id>:AppleOsX" to adopt an existing UEM profile
    into state on the first apply. Omit import_id (or set to null) for a
    fresh create. All passcode policy fields are optional; omitting a field
    leaves the UEM default in place.

    Example:
      passcode_profiles = {
        corporate = {
          name                       = "macOS Passcode — Corporate"
          import_id                  = "209562:AppleOsX"
          require_passcode_on_device = true
          minimum_passcode_length    = 8
          max_failed_attempts        = 10
        }
        kiosk = {
          name                       = "macOS Passcode — Kiosk"
          require_passcode_on_device = true
          allow_simple_value         = true
          minimum_passcode_length    = 4
        }
      }
  EOT
  type = map(object({
    name                                 = string
    import_id                            = optional(string)
    require_passcode_on_device           = optional(bool)
    allow_simple_value                   = optional(bool)
    require_alphanumeric_value           = optional(bool)
    minimum_passcode_length              = optional(number)
    minimum_number_of_complex_characters = optional(string)
    maximum_passcode_age                 = optional(string)
    auto_lock                            = optional(string)
    grace_period                         = optional(number)
    max_failed_attempts                  = optional(number)
    pin_history                          = optional(number)
    minutes_until_failed_login_reset     = optional(number)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: management-macOS-custom-settings
# -----------------------------------------------------------------------------

variable "custom_settings_profiles" {
  description = <<-EOT
    Map of macOS custom settings profiles to manage, keyed by a logical name that
    becomes the Terraform resource key (e.g. "screensaver", "loginwindow").

    Set import_id = "<profile_id>:AppleOsX" to adopt an existing UEM profile into
    state on the first apply (root import.tf). Omit import_id for a fresh create.

    Example:
      custom_settings_profiles = {
        screensaver = {
          name        = "macOS Custom — Screen Saver"
          import_id   = "214302:AppleOsX"
          description = "Screen saver idle time"
          custom_settings_list = [
            {
              custom_settings = "<dict>...</dict>"
            }
          ]
        }
      }
  EOT
  type = map(object({
    name        = string
    import_id   = optional(string)
    description = optional(string)
    custom_settings_list = optional(list(object({
      custom_settings = string
    })), [])
  }))
  default = {}

  validation {
    condition = (
      length(var.custom_settings_profiles) == 0 || var.include_macos_custom_settings
    )
    error_message = "Set include_macos_custom_settings = true whenever custom_settings_profiles is non-empty. Otherwise the module is skipped and import blocks in import.tf will not run (terraform plan will not show imports)."
  }
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: network-macOS-wifi
# -----------------------------------------------------------------------------

variable "wifi_profile_name" {
  description = "Display name for the macOS Wi-Fi profile"
  type        = string
  default     = "macOS Wi-Fi Network"
}

variable "wifi_networks" {
  description = "List of Wi-Fi network configurations"
  type = list(object({
    network_interface                     = optional(string, "BuiltInWireless")
    service_set_identifier                = string
    hidden_network                        = optional(bool, false)
    auto_join                             = optional(bool, true)
    disable_association_mac_randomization = optional(bool, false)
    security_type                         = string
    password                              = optional(string, "")
    tls                                   = optional(bool, false)
    tls_minimum_version                   = optional(string, "")
    tls_maximum_version                   = optional(string, "")
    user_name                             = optional(string, "")
    identity_certificate                  = optional(string, "")
    allow_trust_exceptions                = optional(bool, false)
    proxy_type                            = optional(string, "None")
  }))
  default = []
}

variable "wifi_credentials" {
  description = "Optional certificate credentials for EAP authentication"
  type = list(object({
    credential_source                = string
    credential_name                  = string
    certificate_payload              = optional(string, "")
    certificate_password             = optional(string, "")
    certificate_authority            = optional(number)
    certificate_template             = optional(number)
    allow_access_to_all_applications = optional(bool, false)
    key_is_extractable               = optional(bool, true)
  }))
  default   = []
  sensitive = true
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: security-macOS-disk-encryption
# -----------------------------------------------------------------------------

variable "disk_encryption_profiles" {
  description = <<-EOT
    Map of macOS disk encryption (FileVault 2) profiles to manage, keyed by a
    logical name that becomes the Terraform resource key (e.g. "corporate",
    "kiosk").

    Set import_id = "<profile_id>:AppleOsX" to adopt an existing UEM profile
    into state on the first apply. Omit import_id (or set to null) for a fresh
    create. All nested blocks (airwatch, filevault2, mcx) and their fields are
    optional — omit a field to leave the UEM default in place, or omit a whole
    block to skip that payload section.

    Example:
      disk_encryption_profiles = {
        corporate = {
          name      = "macOS Disk Encryption — Corporate"
          import_id = "215031:AppleOsX"
          airwatch = {
            store_key           = true
            use_intelligent_hub = true
          }
          filevault2 = {
            enable                        = true
            show_recovery_key             = true
            recovery_type                 = 1
            prompt_to_enable_filevault_at = 1
          }
          mcx = {
            destroy_fv_key_on_standby = false
          }
        }
      }
  EOT
  type = map(object({
    name        = string
    import_id   = optional(string)
    description = optional(string)

    airwatch = optional(object({
      store_key                                         = optional(bool)
      rotate_key_after                                  = optional(number)
      use_intelligent_hub                               = optional(bool)
      notify_user_for_encryption                        = optional(bool)
      encryption_notification_title                     = optional(string)
      encryption_notification_message                   = optional(string)
      encryption_max_notify_attempts                    = optional(number)
      encryption_notification_retry_interval_in_hours   = optional(number)
      encryption_action_after_last_notification         = optional(number)
      enable_recovery_key                               = optional(bool)
      recovery_key_notification_title                   = optional(string)
      recovery_key_notification_message                 = optional(string)
      recovery_key_notification_retry_interval_in_hours = optional(number)
      recovery_key_prompt_title                         = optional(string)
      recovery_key_prompt_message                       = optional(string)
      recovery_key_success_title                        = optional(string)
      recovery_key_success_message                      = optional(string)
      recovery_key_error_title                          = optional(string)
      recovery_key_error_message                        = optional(string)
      recovery_key_max_failure_count                    = optional(number)
    }))

    filevault2 = optional(object({
      enable                           = optional(bool)
      show_recovery_key                = optional(bool)
      recovery_type                    = optional(number)
      filevault_enterprise_certificate = optional(string)
      filevault_user                   = optional(number)
      username                         = optional(string)
      prompt_to_enable_filevault_at    = optional(number)
      number_of_times_user_can_bypass  = optional(number)
    }))

    mcx = optional(object({
      destroy_fv_key_on_standby = optional(bool)
    }))
  }))
  default = {}

  validation {
    condition = (
      length(var.disk_encryption_profiles) == 0 || var.include_macos_disk_encryption
    )
    error_message = "Set include_macos_disk_encryption = true whenever disk_encryption_profiles is non-empty. Otherwise the module is skipped and import blocks in import.tf will not run (terraform plan will not show imports)."
  }
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: security-macOS-gatekeeper
# -----------------------------------------------------------------------------

variable "gatekeeper_profiles" {
  description = <<-EOT
    Map of macOS Security & Privacy (Gatekeeper) profiles to manage, keyed by
    a logical name that becomes the Terraform resource key (e.g. "corporate",
    "kiosk").

    Set import_id = "<profile_id>:AppleOsX" to adopt an existing UEM profile
    into state on the first apply (root import.tf). Omit import_id for a
    fresh create. All policy fields are optional; omitting a field leaves
    the UEM default in place.

    Example:
      gatekeeper_profiles = {
        corporate = {
          name                 = "macOS Security & Privacy"
          import_id            = "219874:AppleOsX"
          allow_screen_capture = true
          allow_handoff        = false
        }
      }
  EOT
  type = map(object({
    name                             = string
    import_id                        = optional(string)
    description                      = optional(string)
    allow_auto_unlock                = optional(bool)
    allow_fingerprint_for_unlock     = optional(bool)
    allow_handoff                    = optional(bool)
    allow_screen_capture             = optional(bool)
    enable_app_software_update_delay = optional(bool)
    enable_software_update_delay     = optional(bool)
    enforced_software_update_delay   = optional(number)
  }))
  default = {}

  validation {
    condition = (
      length(var.gatekeeper_profiles) == 0 || var.include_macos_gatekeeper
    )
    error_message = "Set include_macos_gatekeeper = true whenever gatekeeper_profiles is non-empty. Otherwise the module is skipped and import blocks in import.tf will not run (terraform plan will not show imports)."
  }
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: credentials-macOS-certificates
# -----------------------------------------------------------------------------

variable "certificates_profile_name" {
  description = "Display name for the macOS certificates profile"
  type        = string
  default     = "macOS Certificates"
}

variable "certificates_list" {
  description = "List of certificate credentials to deploy"
  type = list(object({
    credential_source                = string
    credential_name                  = string
    certificate_payload              = optional(string, "")
    certificate_password             = optional(string, "")
    certificate_authority            = optional(number)
    certificate_template             = optional(number)
    allow_access_to_all_applications = optional(bool, false)
    key_is_extractable               = optional(bool, true)
  }))
  default   = []
  sensitive = true
}

# -----------------------------------------------------------------------------
# Module-Specific Inputs: macOS applications and assignment
# -----------------------------------------------------------------------------

variable "mac_apps" {
  description = <<-EOT
    Map of macOS application payloads and assignments to manage, keyed by a
    logical name that becomes the Terraform resource key.

    Must be non-empty only when include_macos_apps is true.
  EOT
  type = map(object({
    org_group_id    = number
    dmg_file_path   = string
    plist_file_path = string
    app_version     = string

    assignment = object({
      excluded_smart_groups = list(string)
      assignments = list(object({
        priority = number
        distribution = object({
          name                = string
          description         = string
          smart_groups        = list(string)
          app_delivery_method = string
        })
        restriction = object({
          remove_on_unenroll = bool
        })
      }))
    })
  }))
  default = {}

  validation {
    condition = (
      length(var.mac_apps) == 0 || var.include_macos_apps
    )
    error_message = "Set include_macos_apps = true whenever mac_apps is non-empty."
  }
}