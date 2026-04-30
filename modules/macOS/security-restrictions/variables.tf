variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "profiles" {
  description = "Map of macOS Restrictions profiles to manage. Key = logical name used as the Terraform resource key."
  type = map(object({
    name        = string
    import_id   = optional(string) # "<profile_id>:AppleOsX" — null means fresh create
    assignment_type = optional(string) # UEM assignment_type; defaults to "Auto" when null
    description = optional(string, "Restricts macOS device functionality, applications, sharing, and system preferences")
    assigned_smart_groups                = optional(list(string)) # UEM Smart Group IDs; omit or [] for no assignment via this field
    excluded_smart_groups                = optional(list(string))

    # Application restrictions
    applications = optional(object({
      allow_application                                 = optional(list(string))
      allow_folders                                     = optional(list(string))
      disallow_folders                                  = optional(list(string))
      restrict_which_applications_are_allowed_to_launch = optional(bool)

      app_store = optional(object({
        allow_app_store_app_adoption                    = optional(bool)
        require_admin_password_to_install_or_update_app = optional(bool)
        restrict_app_store_to_software_updates_only     = optional(bool)
      }))

      apple_music = optional(object({
        allow_music_service = optional(bool)
      }))

      camera = optional(object({
        allow_use_of_built_in_camera = optional(bool)
      }))

      game_centre = optional(object({
        allow_adding_game_center_friends = optional(bool)
        allow_game_center_modification   = optional(bool)
        allow_multiplayer_gaming         = optional(bool)
        allow_use_of_game_center         = optional(bool)
      }))

      safari = optional(object({
        allow_deprecated_web_kit_tls = optional(bool)
        allow_safari_auto_fill       = optional(bool)
      }))
    }))

    # Desktop restrictions
    desktop = optional(object({
      desktop_picture_path = optional(string)
      lock_desktop_picture = optional(bool)
    }))

    # Functionality restrictions
    functionality = optional(object({
      air_print = optional(object({
        allow_air_print                         = optional(bool)
        allow_air_print_ibeacon_discovery       = optional(bool)
        force_air_print_trusted_tls_requirement = optional(bool)
      }))

      content_caching = optional(object({
        allow_content_caching = optional(bool)
      }))

      icloud = optional(object({
        allow_air_print                              = optional(bool)
        allow_air_print_ibeacon_discovery            = optional(bool)
        allow_cloud_desktop_and_documents            = optional(bool)
        allow_deprecated_web_kit_tls                 = optional(bool)
        allow_icloud_fmm                             = optional(bool)
        allow_icloud_address_book                    = optional(bool)
        allow_icloud_btmm                            = optional(bool)
        allow_icloud_bookmarks                       = optional(bool)
        allow_icloud_calendar                        = optional(bool)
        allow_icloud_documents_and_data              = optional(bool)
        allow_icloud_keychain_sync                   = optional(bool)
        allow_icloud_mail                            = optional(bool)
        allow_icloud_notes                           = optional(bool)
        allow_icloud_reminders                       = optional(bool)
        allow_password_auto_fill                     = optional(bool)
        allow_password_proximity_requests            = optional(bool)
        allow_password_sharing                       = optional(bool)
        allow_use_icloud_password_for_local_accounts = optional(bool)
        force_air_print_trusted_tls_requirement      = optional(bool)
      }))

      passwords = optional(object({
        allow_password_auto_fill          = optional(bool)
        allow_password_proximity_requests = optional(bool)
        allow_password_sharing            = optional(bool)
      }))

      spotlight = optional(object({
        allow_spotlight_suggestions = optional(bool)
      }))
    }))

    # Media restrictions
    media = optional(object({
      auto_eject_media = optional(bool)

      disk_media_cds = optional(object({
        allow        = optional(bool)
        authenticate = optional(bool)
        read_only    = optional(bool)
      }))
      disk_media_dvds = optional(object({
        allow        = optional(bool)
        authenticate = optional(bool)
        read_only    = optional(bool)
      }))
      external_hard_disk_media_access = optional(object({
        allow        = optional(bool)
        authenticate = optional(bool)
        read_only    = optional(bool)
      }))
      hard_disk_dvd_ram = optional(object({
        allow        = optional(bool)
        authenticate = optional(bool)
        read_only    = optional(bool)
      }))
      hard_disk_images = optional(object({
        allow        = optional(bool)
        authenticate = optional(bool)
        read_only    = optional(bool)
      }))
      internal_hard_disk_media_access = optional(object({
        allow        = optional(bool)
        authenticate = optional(bool)
        read_only    = optional(bool)
      }))

      network_access = optional(object({
        air_drop = optional(bool)
      }))

      recordable_disc = optional(object({
        burn_support = optional(object({
          allow        = optional(bool)
          authenticate = optional(bool)
          read_only    = optional(bool)
        }))
      }))
    }))

    # System Preferences pane restrictions
    preferences = optional(object({
      accessibility            = optional(bool)
      app_store                = optional(bool)
      bluetooth                = optional(bool)
      cds_and_dvds             = optional(bool)
      date_and_time            = optional(bool)
      desktop_and_screen_saver = optional(bool)
      dictation_and_speech     = optional(bool)
      displays                 = optional(bool)
      dock                     = optional(bool)
      enabled_preference_panes = optional(bool)
      energy_saver             = optional(bool)
      extensions               = optional(bool)
      fibre_channel            = optional(bool)
      flash_player             = optional(bool)
      general                  = optional(bool)
      ink                      = optional(bool)
      internet_accounts        = optional(bool)
      keyboard                 = optional(bool)
      language_and_text        = optional(bool)
      mission_control          = optional(bool)
      mobile_me                = optional(bool)
      mouse                    = optional(bool)
      network                  = optional(bool)
      notifications            = optional(bool)
      parental_controls        = optional(bool)
      preference_behavior      = optional(string)
      print_and_scan           = optional(bool)
      profiles                 = optional(bool)
      security_and_privacy     = optional(bool)
      sharing                  = optional(bool)
      software_update          = optional(bool)
      sound                    = optional(bool)
      spotlight                = optional(bool)
      startup_disk             = optional(bool)
      time_machine             = optional(bool)
      trackpad                 = optional(bool)
      users_and_groups         = optional(bool)
      xsan                     = optional(bool)
      icloud                   = optional(bool)
    }))

    # Sharing services restrictions
    sharing = optional(object({
      add_to_aperture                             = optional(bool)
      add_to_reading_list                         = optional(bool)
      add_to_iphoto                               = optional(bool)
      air_drop                                    = optional(bool)
      automatically_enable_new_sharing_services   = optional(bool)
      facebook                                    = optional(bool)
      mail                                        = optional(bool)
      messages                                    = optional(bool)
      restrict_which_sharing_services_are_enabled = optional(bool)
      sina_weibo                                  = optional(bool)
      twitter                                     = optional(bool)
      video_services                              = optional(bool)
    }))

    # Widgets restrictions
    widgets = optional(object({
      allow_only_configured_widgets = optional(bool)
      allowed_widgets               = optional(list(string))
    }))
  }))
  default = {}
}
