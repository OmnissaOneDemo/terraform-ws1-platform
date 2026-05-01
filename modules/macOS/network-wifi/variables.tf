variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "profiles" {
  description = <<-EOT
    Map of macOS Wi-Fi profiles to manage. Key = logical name used as the
    Terraform resource key.

    Set import_id = "<profile_id>:AppleOsX" to adopt an existing UEM profile
    into state on the first apply. network_list and credentials_list are
    optional — leave them empty to keep whatever UEM already has on an
    imported profile (no drift), or populate them to manage networks
    declaratively (or to create a new profile).
  EOT
  type = map(object({
    name                  = string
    import_id             = optional(string) # "<profile_id>:AppleOsX" — null means fresh create
    assignment_type       = optional(string) # UEM assignment_type; defaults to "Auto" when null
    description           = optional(string)
    assigned_smart_groups = optional(list(string)) # UEM Smart Group IDs; omit or [] for no assignment via this field
    excluded_smart_groups = optional(list(string))

    # NOTE: bool/string fields are intentionally left without defaults. The
    # provider only writes booleans into state when UEM returns true, so
    # giving an unspecified field a `false` default here would create a
    # permanent diff against state for imported profiles.
    network_list = optional(list(object({
      # Required
      service_set_identifier = string
      security_type          = string

      # General
      network_interface                     = optional(string)
      hidden_network                        = optional(bool)
      auto_join                             = optional(bool)
      disable_association_mac_randomization = optional(bool)

      # PSK / WPA-Personal
      password = optional(string)

      # macOS-specific
      use_as_login_window_configuration = optional(bool)
      use_directory_authentication      = optional(bool)

      # EAP family toggles
      tls                 = optional(bool)
      ttls                = optional(bool)
      leap                = optional(bool)
      peap                = optional(bool)
      eap_fast            = optional(bool)
      eap_sim             = optional(bool)
      eap_aka             = optional(bool)
      tls_minimum_version = optional(string)
      tls_maximum_version = optional(string)

      # EAP credentials
      user_name              = optional(string)
      user_password          = optional(string)
      identity_certificate   = optional(string)
      inner_identity         = optional(string)
      outer_identity         = optional(string)
      use_pac                = optional(bool)
      allow_two_rands        = optional(bool)
      trusted_certificates   = optional(list(string))
      allow_trust_exceptions = optional(bool)

      # Proxy
      proxy_type        = optional(string)
      proxy_server      = optional(string)
      proxy_server_port = optional(number)
      proxy_username    = optional(string)
      proxy_password    = optional(string)
      proxy_url         = optional(string)
      pac_fallback      = optional(bool)
    })), [])

    credentials_list = optional(list(object({
      credential_source                = optional(string)
      credential_name                  = optional(string)
      certificate_payload              = optional(string)
      certificate_password             = optional(string)
      certificate_id                   = optional(number)
      certificate_authority            = optional(number)
      certificate_template             = optional(number)
      allow_access_to_all_applications = optional(bool)
      key_is_extractable               = optional(bool)
    })), [])
  }))
  default = {}

}

variable "cert_passwords" {
  description = <<-EOT
    Optional map of profile key -> PKCS#12 (.pfx / .p12) password. When a
    key matches an entry in var.profiles, the value is injected as
    certificate_password on that profile's first credentials_list entry.
    Mirrors the wifi_passwords pattern — pass via TF_VAR_cert_passwords
    (JSON object) so the password never lands in terraform.tfvars or shell
    history.
  EOT
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "pfx_files" {
  description = <<-EOT
    Optional map of profile key -> filesystem path to a PKCS#12 (.pfx / .p12)
    bundle. When a key matches an entry in var.profiles, the file is loaded
    via filebase64() and injected as certificate_payload on that profile's
    first credentials_list entry. Lets you keep the cert path in
    terraform.tfvars (a literal string) without needing filebase64 there
    (which only works in .tf files, not .tfvars).
  EOT
  type        = map(string)
  default     = {}
}

variable "wifi_passwords" {
  description = <<-EOT
    Optional map of profile key -> PSK. When a key matches an entry in
    var.profiles, the value overrides password on that profile's first
    network_list entry. Lets you keep the PSK out of terraform.tfvars by
    supplying it via TF_VAR_wifi_passwords (JSON object) instead.
  EOT
  type        = map(string)
  default     = {}
  sensitive   = true
}
