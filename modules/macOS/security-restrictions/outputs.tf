output "profiles" {
  description = "Map of managed Restrictions profile details, keyed by the same keys as var.profiles. Fields reflect the live state returned by UEM after apply — null means the field was not set and UEM is using its default."
  value = {
    for k, v in uem_profile.macos_restrictions : k => {
      # Profile identity
      id              = v.id
      name            = v.name
      uuid            = v.uuid
      import_id       = "${v.id}:${v.platform}"
      platform        = v.platform
      profile_context = v.profile_context
      org_group_id    = v.org_group_id
      assignment_type = v.assignment_type
      profile_scope   = v.profile_scope
      is_active       = v.is_active
      description     = v.description
      assigned_smart_groups = try(v.assigned_smart_groups, null)
      excluded_smart_groups = try(v.excluded_smart_groups, null)

      # Restrictions payload — null when no restrictions block was configured
      restrictions = v.restrictions == null ? null : {
        applications = try(v.restrictions.applications, null) == null ? null : {
          allow_application                                 = try(v.restrictions.applications.allow_application, null)
          allow_folders                                     = try(v.restrictions.applications.allow_folders, null)
          disallow_folders                                  = try(v.restrictions.applications.disallow_folders, null)
          restrict_which_applications_are_allowed_to_launch = try(v.restrictions.applications.restrict_which_applications_are_allowed_to_launch, null)

          app_store = try(v.restrictions.applications.app_store, null) == null ? null : {
            allow_app_store_app_adoption                    = try(v.restrictions.applications.app_store.allow_app_store_app_adoption, null)
            require_admin_password_to_install_or_update_app = try(v.restrictions.applications.app_store.require_admin_password_to_install_or_update_app, null)
            restrict_app_store_to_software_updates_only     = try(v.restrictions.applications.app_store.restrict_app_store_to_software_updates_only, null)
          }

          apple_music = try(v.restrictions.applications.apple_music, null) == null ? null : {
            allow_music_service = try(v.restrictions.applications.apple_music.allow_music_service, null)
          }

          camera = try(v.restrictions.applications.camera, null) == null ? null : {
            allow_use_of_built_in_camera = try(v.restrictions.applications.camera.allow_use_of_built_in_camera, null)
          }

          game_centre = try(v.restrictions.applications.game_centre, null) == null ? null : {
            allow_adding_game_center_friends = try(v.restrictions.applications.game_centre.allow_adding_game_center_friends, null)
            allow_game_center_modification   = try(v.restrictions.applications.game_centre.allow_game_center_modification, null)
            allow_multiplayer_gaming         = try(v.restrictions.applications.game_centre.allow_multiplayer_gaming, null)
            allow_use_of_game_center         = try(v.restrictions.applications.game_centre.allow_use_of_game_center, null)
          }

          safari = try(v.restrictions.applications.safari, null) == null ? null : {
            allow_deprecated_web_kit_tls = try(v.restrictions.applications.safari.allow_deprecated_web_kit_tls, null)
            allow_safari_auto_fill       = try(v.restrictions.applications.safari.allow_safari_auto_fill, null)
          }
        }

        desktop = try(v.restrictions.desktop, null) == null ? null : {
          desktop_picture_path = try(v.restrictions.desktop.desktop_picture_path, null)
          lock_desktop_picture = try(v.restrictions.desktop.lock_desktop_picture, null)
        }

        functionality = try(v.restrictions.functionality, null) == null ? null : {
          air_print = try(v.restrictions.functionality.air_print, null) == null ? null : {
            allow_air_print                         = try(v.restrictions.functionality.air_print.allow_air_print, null)
            allow_air_print_ibeacon_discovery       = try(v.restrictions.functionality.air_print.allow_air_print_ibeacon_discovery, null)
            force_air_print_trusted_tls_requirement = try(v.restrictions.functionality.air_print.force_air_print_trusted_tls_requirement, null)
          }

          content_caching = try(v.restrictions.functionality.content_caching, null) == null ? null : {
            allow_content_caching = try(v.restrictions.functionality.content_caching.allow_content_caching, null)
          }

          icloud = try(v.restrictions.functionality.icloud, null) == null ? null : {
            allow_air_print                              = try(v.restrictions.functionality.icloud.allow_air_print, null)
            allow_air_print_ibeacon_discovery            = try(v.restrictions.functionality.icloud.allow_air_print_ibeacon_discovery, null)
            allow_cloud_desktop_and_documents            = try(v.restrictions.functionality.icloud.allow_cloud_desktop_and_documents, null)
            allow_deprecated_web_kit_tls                 = try(v.restrictions.functionality.icloud.allow_deprecated_web_kit_tls, null)
            allow_icloud_fmm                             = try(v.restrictions.functionality.icloud.allow_icloud_fmm, null)
            allow_icloud_address_book                    = try(v.restrictions.functionality.icloud.allow_icloud_address_book, null)
            allow_icloud_btmm                            = try(v.restrictions.functionality.icloud.allow_icloud_btmm, null)
            allow_icloud_bookmarks                       = try(v.restrictions.functionality.icloud.allow_icloud_bookmarks, null)
            allow_icloud_calendar                        = try(v.restrictions.functionality.icloud.allow_icloud_calendar, null)
            allow_icloud_documents_and_data              = try(v.restrictions.functionality.icloud.allow_icloud_documents_and_data, null)
            allow_icloud_keychain_sync                   = try(v.restrictions.functionality.icloud.allow_icloud_keychain_sync, null)
            allow_icloud_mail                            = try(v.restrictions.functionality.icloud.allow_icloud_mail, null)
            allow_icloud_notes                           = try(v.restrictions.functionality.icloud.allow_icloud_notes, null)
            allow_icloud_reminders                       = try(v.restrictions.functionality.icloud.allow_icloud_reminders, null)
            allow_password_auto_fill                     = try(v.restrictions.functionality.icloud.allow_password_auto_fill, null)
            allow_password_proximity_requests            = try(v.restrictions.functionality.icloud.allow_password_proximity_requests, null)
            allow_password_sharing                       = try(v.restrictions.functionality.icloud.allow_password_sharing, null)
            allow_use_icloud_password_for_local_accounts = try(v.restrictions.functionality.icloud.allow_use_icloud_password_for_local_accounts, null)
            force_air_print_trusted_tls_requirement      = try(v.restrictions.functionality.icloud.force_air_print_trusted_tls_requirement, null)
          }

          passwords = try(v.restrictions.functionality.passwords, null) == null ? null : {
            allow_password_auto_fill          = try(v.restrictions.functionality.passwords.allow_password_auto_fill, null)
            allow_password_proximity_requests = try(v.restrictions.functionality.passwords.allow_password_proximity_requests, null)
            allow_password_sharing            = try(v.restrictions.functionality.passwords.allow_password_sharing, null)
          }

          spotlight = try(v.restrictions.functionality.spotlight, null) == null ? null : {
            allow_spotlight_suggestions = try(v.restrictions.functionality.spotlight.allow_spotlight_suggestions, null)
          }
        }

        media = try(v.restrictions.media, null) == null ? null : {
          auto_eject_media = try(v.restrictions.media.auto_eject_media, null)

          disk_media_cds = try(v.restrictions.media.disk_media_cds, null) == null ? null : {
            allow        = try(v.restrictions.media.disk_media_cds.allow, null)
            authenticate = try(v.restrictions.media.disk_media_cds.authenticate, null)
            read_only    = try(v.restrictions.media.disk_media_cds.read_only, null)
          }
          disk_media_dvds = try(v.restrictions.media.disk_media_dvds, null) == null ? null : {
            allow        = try(v.restrictions.media.disk_media_dvds.allow, null)
            authenticate = try(v.restrictions.media.disk_media_dvds.authenticate, null)
            read_only    = try(v.restrictions.media.disk_media_dvds.read_only, null)
          }
          external_hard_disk_media_access = try(v.restrictions.media.external_hard_disk_media_access, null) == null ? null : {
            allow        = try(v.restrictions.media.external_hard_disk_media_access.allow, null)
            authenticate = try(v.restrictions.media.external_hard_disk_media_access.authenticate, null)
            read_only    = try(v.restrictions.media.external_hard_disk_media_access.read_only, null)
          }
          hard_disk_dvd_ram = try(v.restrictions.media.hard_disk_dvd_ram, null) == null ? null : {
            allow        = try(v.restrictions.media.hard_disk_dvd_ram.allow, null)
            authenticate = try(v.restrictions.media.hard_disk_dvd_ram.authenticate, null)
            read_only    = try(v.restrictions.media.hard_disk_dvd_ram.read_only, null)
          }
          hard_disk_images = try(v.restrictions.media.hard_disk_images, null) == null ? null : {
            allow        = try(v.restrictions.media.hard_disk_images.allow, null)
            authenticate = try(v.restrictions.media.hard_disk_images.authenticate, null)
            read_only    = try(v.restrictions.media.hard_disk_images.read_only, null)
          }
          internal_hard_disk_media_access = try(v.restrictions.media.internal_hard_disk_media_access, null) == null ? null : {
            allow        = try(v.restrictions.media.internal_hard_disk_media_access.allow, null)
            authenticate = try(v.restrictions.media.internal_hard_disk_media_access.authenticate, null)
            read_only    = try(v.restrictions.media.internal_hard_disk_media_access.read_only, null)
          }

          network_access = try(v.restrictions.media.network_access, null) == null ? null : {
            air_drop = try(v.restrictions.media.network_access.air_drop, null)
          }

          recordable_disc = try(v.restrictions.media.recordable_disc, null) == null ? null : {
            burn_support = try(v.restrictions.media.recordable_disc.burn_support, null) == null ? null : {
              allow        = try(v.restrictions.media.recordable_disc.burn_support.allow, null)
              authenticate = try(v.restrictions.media.recordable_disc.burn_support.authenticate, null)
              read_only    = try(v.restrictions.media.recordable_disc.burn_support.read_only, null)
            }
          }
        }

        preferences = try(v.restrictions.preferences, null) == null ? null : {
          accessibility            = try(v.restrictions.preferences.accessibility, null)
          app_store                = try(v.restrictions.preferences.app_store, null)
          bluetooth                = try(v.restrictions.preferences.bluetooth, null)
          cds_and_dvds             = try(v.restrictions.preferences.cds_and_dvds, null)
          date_and_time            = try(v.restrictions.preferences.date_and_time, null)
          desktop_and_screen_saver = try(v.restrictions.preferences.desktop_and_screen_saver, null)
          dictation_and_speech     = try(v.restrictions.preferences.dictation_and_speech, null)
          displays                 = try(v.restrictions.preferences.displays, null)
          dock                     = try(v.restrictions.preferences.dock, null)
          enabled_preference_panes = try(v.restrictions.preferences.enabled_preference_panes, null)
          energy_saver             = try(v.restrictions.preferences.energy_saver, null)
          extensions               = try(v.restrictions.preferences.extensions, null)
          fibre_channel            = try(v.restrictions.preferences.fibre_channel, null)
          flash_player             = try(v.restrictions.preferences.flash_player, null)
          general                  = try(v.restrictions.preferences.general, null)
          ink                      = try(v.restrictions.preferences.ink, null)
          internet_accounts        = try(v.restrictions.preferences.internet_accounts, null)
          keyboard                 = try(v.restrictions.preferences.keyboard, null)
          language_and_text        = try(v.restrictions.preferences.language_and_text, null)
          mission_control          = try(v.restrictions.preferences.mission_control, null)
          mobile_me                = try(v.restrictions.preferences.mobile_me, null)
          mouse                    = try(v.restrictions.preferences.mouse, null)
          network                  = try(v.restrictions.preferences.network, null)
          notifications            = try(v.restrictions.preferences.notifications, null)
          parental_controls        = try(v.restrictions.preferences.parental_controls, null)
          preference_behavior      = try(v.restrictions.preferences.preference_behavior, null)
          print_and_scan           = try(v.restrictions.preferences.print_and_scan, null)
          profiles                 = try(v.restrictions.preferences.profiles, null)
          security_and_privacy     = try(v.restrictions.preferences.security_and_privacy, null)
          sharing                  = try(v.restrictions.preferences.sharing, null)
          software_update          = try(v.restrictions.preferences.software_update, null)
          sound                    = try(v.restrictions.preferences.sound, null)
          spotlight                = try(v.restrictions.preferences.spotlight, null)
          startup_disk             = try(v.restrictions.preferences.startup_disk, null)
          time_machine             = try(v.restrictions.preferences.time_machine, null)
          trackpad                 = try(v.restrictions.preferences.trackpad, null)
          users_and_groups         = try(v.restrictions.preferences.users_and_groups, null)
          xsan                     = try(v.restrictions.preferences.xsan, null)
          icloud                   = try(v.restrictions.preferences.icloud, null)
        }

        sharing = try(v.restrictions.sharing, null) == null ? null : {
          add_to_aperture                             = try(v.restrictions.sharing.add_to_aperture, null)
          add_to_reading_list                         = try(v.restrictions.sharing.add_to_reading_list, null)
          add_to_iphoto                               = try(v.restrictions.sharing.add_to_iphoto, null)
          air_drop                                    = try(v.restrictions.sharing.air_drop, null)
          automatically_enable_new_sharing_services   = try(v.restrictions.sharing.automatically_enable_new_sharing_services, null)
          facebook                                    = try(v.restrictions.sharing.facebook, null)
          mail                                        = try(v.restrictions.sharing.mail, null)
          messages                                    = try(v.restrictions.sharing.messages, null)
          restrict_which_sharing_services_are_enabled = try(v.restrictions.sharing.restrict_which_sharing_services_are_enabled, null)
          sina_weibo                                  = try(v.restrictions.sharing.sina_weibo, null)
          twitter                                     = try(v.restrictions.sharing.twitter, null)
          video_services                              = try(v.restrictions.sharing.video_services, null)
        }

        widgets = try(v.restrictions.widgets, null) == null ? null : {
          allow_only_configured_widgets = try(v.restrictions.widgets.allow_only_configured_widgets, null)
          allowed_widgets               = try(v.restrictions.widgets.allowed_widgets, null)
        }
      }
    }
  }
}
