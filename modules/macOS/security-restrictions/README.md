# security-macOS-restrictions

Manages one or more Workspace ONE UEM Restrictions profiles for macOS devices.
Profiles are declared as a map so you can manage any number in a single module
call — some imported from UEM, some created fresh — without duplicating HCL.

> **Warning:** Importing existing restrictions profiles from UEM (the `import_id` workflow and related steps in this document) is **not supported** for this module yet. Use Terraform to create new profiles only until import support is available.

## What it configures

- **Applications** — allow/disallow application and folder launches, App Store controls, Apple Music, Camera, Game Center, Safari
- **Desktop** — lock and/or set the desktop picture
- **Functionality** — AirPrint, Content Caching, iCloud services, Passwords, Spotlight suggestions
- **Media** — auto-eject, per-media-type access (allow/authenticate/read-only), AirDrop, burn support
- **Preferences** — enable/disable individual System Preferences panes
- **Sharing** — enable/disable Mail, Messages, AirDrop, Facebook, Twitter and other sharing services
- **Widgets** — restrict to an allow-list of widget bundle IDs

## Prerequisites

- Workspace ONE UEM tenant with API access
- Organization group ID where profiles will be assigned
- Provider credentials set via environment variables (see `providers.tf`)
- UEM console access to look up profile IDs and current settings

---

## Workflow

### 1. Import an existing profile — verify no change is detected

Adopt a profile that already exists in UEM into Terraform state, then confirm
Terraform sees it as up-to-date.

**Step 1 — Find the profile ID**

```bash
../../../scripts/list-profiles.sh --platform AppleOsX
```

Note the numeric ID (e.g. `215031`).

**Step 2 — Add the profile to `terraform.tfvars`**

```hcl
org_group_id = "117136"

profiles = {
  corporate = {
    name      = "macOS Restrictions"
    import_id = "215031:AppleOsX"   # triggers import on first apply
  }
}
```

**Step 3 — Apply (import happens here)**

```bash
terraform apply
```

(`terraform init` is not required while the `omnissa/uem` provider is loaded
via `dev_overrides` from the repo-root `dev.tfrc`.)

Terraform reads the live profile from UEM and saves it to state.

**Step 4 — Verify no changes are detected**

```bash
terraform plan
```

Expected output: `No changes. Your infrastructure matches the configuration.`

If a diff appears, the UEM profile has settings not reflected in your tfvars.
Adjust the values to match, or let Terraform enforce your desired state.

---

### 2. Add a new profile alongside the imported one

Create a brand-new restrictions profile in UEM while continuing to manage the
imported one.

**Step 1 — Add a second entry to `terraform.tfvars` (no `import_id`)**

```hcl
org_group_id = "117136"

profiles = {
  # Existing — already in state
  corporate = {
    name      = "macOS Restrictions"
    import_id = "215031:AppleOsX"
    applications = {
      camera = {
        allow_use_of_built_in_camera = false
      }
    }
  }

  # New — Terraform will create this in UEM
  kiosk = {
    name        = "macOS Restrictions — Honored Fields"
    description = "All Restrictions fields the UEM server actually honored (probe-confirmed). Initialized to false/disabled."

    applications = {
      restrict_which_applications_are_allowed_to_launch = false

      app_store = {
        allow_app_store_app_adoption                    = false
        require_admin_password_to_install_or_update_app = false
        restrict_app_store_to_software_updates_only     = false
      }

      apple_music = {
        allow_music_service = false
      }

      camera = {
        allow_use_of_built_in_camera = false
      }

      game_centre = {
        allow_adding_game_center_friends = false
        allow_game_center_modification   = false
        allow_multiplayer_gaming         = false
        allow_use_of_game_center         = false
      }

      safari = {
        allow_deprecated_web_kit_tls = false
        allow_safari_auto_fill       = false
      }
    }

    desktop = {
      lock_desktop_picture = false
    }

    functionality = {
      air_print = {
        allow_air_print                         = false
        allow_air_print_ibeacon_discovery       = false
        force_air_print_trusted_tls_requirement = false
      }

      content_caching = {
        allow_content_caching = false
      }

      icloud = {
        allow_air_print                              = false
        allow_air_print_ibeacon_discovery            = false
        allow_cloud_desktop_and_documents            = false
        allow_deprecated_web_kit_tls                 = false
        allow_icloud_fmm                             = false
        allow_icloud_address_book                    = false
        allow_icloud_btmm                            = false
        allow_icloud_bookmarks                       = false
        allow_icloud_calendar                        = false
        allow_icloud_documents_and_data              = false
        allow_icloud_keychain_sync                   = false
        allow_icloud_mail                            = false
        allow_icloud_notes                           = false
        allow_icloud_reminders                       = false
        allow_password_auto_fill                     = false
        allow_password_proximity_requests            = false
        allow_password_sharing                       = false
        allow_use_icloud_password_for_local_accounts = false
        force_air_print_trusted_tls_requirement      = false
      }

      passwords = {
        allow_password_auto_fill          = false
        allow_password_proximity_requests = false
        allow_password_sharing            = false
      }

      spotlight = {
        allow_spotlight_suggestions = false
      }
    }

    media = {
      auto_eject_media = false

      disk_media_cds                  = { allow = false }
      disk_media_dvds                 = { allow = false }
      external_hard_disk_media_access = { allow = false }
      hard_disk_dvd_ram               = { allow = false }
      hard_disk_images                = { allow = false }
      internal_hard_disk_media_access = { allow = false }

      recordable_disc = {
        burn_support = {
          allow        = false
          authenticate = false
          read_only    = false
        }
      }
    }

    preferences = {
      enabled_preference_panes = false
      energy_saver             = false
      extensions               = false
      fibre_channel            = false
      flash_player             = false
      general                  = false
      ink                      = false
      internet_accounts        = false
      keyboard                 = false
      language_and_text        = false
      mission_control          = false
      mobile_me                = false
      mouse                    = false
      network                  = false
      notifications            = false
      parental_controls        = false
      preference_behavior      = "enabled"
      print_and_scan           = false
      profiles                 = false
      security_and_privacy     = false
      sharing                  = false
      software_update          = false
      sound                    = false
      spotlight                = false
      startup_disk             = false
      time_machine             = false
      trackpad                 = false
      users_and_groups         = false
      xsan                     = false
      icloud                   = false
    }

    sharing = {
      automatically_enable_new_sharing_services   = false
      restrict_which_sharing_services_are_enabled = false
      sina_weibo                                  = false
      twitter                                     = false
      video_services                              = false
    }

    widgets = {
      allow_only_configured_widgets = false
    }
  }
}
```

**Step 2 — Preview and apply**

```bash
terraform plan    # shows: 1 to add, 0 to change, 0 to destroy
terraform apply
```

Terraform creates `uem_profile.macos_restrictions["kiosk"]` in UEM and adds it
to state. The `corporate` profile is untouched.

**Step 3 — Confirm both are in state**

```bash
terraform output -json profiles | jq 'keys'
# ["corporate", "kiosk"]
```

---

### 3. Update one setting on one profile

Change a single restrictions field on one profile without touching the other.

**Step 1 — Edit only that entry in `terraform.tfvars`**

For example, add Preferences pane restrictions to `kiosk`:

```hcl
  kiosk = {
    name = "macOS Restrictions — Kiosk"
    applications = {
      camera = {
        allow_use_of_built_in_camera = false
      }
    }
    preferences = {
      app_store           = false
      bluetooth           = false
      network             = false
      preference_behavior = "disallow"
    }
  }
```

Leave the `corporate` block exactly as-is.

**Step 2 — Preview the diff**

```bash
terraform plan
```

Expected output: `1 to change` — only
`uem_profile.macos_restrictions["kiosk"]` is updated. The `corporate` profile
shows no changes.

**Step 3 — Apply**

```bash
terraform apply
```

UEM receives the update for `kiosk` only.

---

### 4. Delete one profile, keep the other

Remove a single profile from UEM while leaving the remaining ones in place.

**Step 1 — Remove the entry from `terraform.tfvars`**

```hcl
profiles = {
  corporate = {
    name      = "macOS Restrictions"
    import_id = "215031:AppleOsX"
    # ...
  }
  # kiosk block removed
}
```

**Step 2 — Preview**

```bash
terraform plan
```

Expected output: `1 to destroy` — only
`uem_profile.macos_restrictions["kiosk"]`. The `corporate` profile shows no
changes.

**Step 3 — Apply**

```bash
terraform apply
```

`kiosk` is deleted from UEM. `corporate` is untouched.

**Alternative — remove from state only (keep in UEM)**

If you want Terraform to stop managing a profile without deleting it from UEM:

```bash
terraform state rm 'uem_profile.macos_restrictions["kiosk"]'
```

Then remove the `kiosk` block from `terraform.tfvars`. The profile remains in
UEM unmanaged.

---

## Authoring tips

- **Omit, don't set to null.** Omitting a field tells the provider not to send
  it, so UEM keeps its default. Only include fields you want to enforce.
- **Sub-blocks are independent.** You can set `applications` without
  `preferences`, or any other combination. Unset sub-blocks are not sent.
- **Media access blocks** (`disk_media_cds`, `disk_media_dvds`,
  `external_hard_disk_media_access`, `hard_disk_dvd_ram`, `hard_disk_images`,
  `internal_hard_disk_media_access`, `recordable_disc.burn_support`) share the
  same three-field shape: `allow`, `authenticate`, `read_only`.
- **Widgets allow-list.** Set `widgets.allow_only_configured_widgets = true`
  together with `widgets.allowed_widgets = [...]` to limit Notification Center
  widgets to a specific set of bundle IDs. Each entry must be a real widget
  bundle ID known to UEM — sending an unknown or placeholder ID returns
  HTTP 422 `Invalid Widget Value`. When in doubt, omit the `widgets` block.
- **Preference pane keys.** Each `preferences.<pane>` bool toggles whether that
  pane is enabled. `preferences.preference_behavior` is a string (e.g.
  `"allow"` / `"disallow"`) that controls how the list of enabled panes is
  interpreted.

---

## Variable reference


| Variable       | Type          | Required | Description                                             |
| -------------- | ------------- | -------- | ------------------------------------------------------- |
| `org_group_id` | `string`      | Yes      | UEM organization group ID for all profiles in this call |
| `profiles`     | `map(object)` | No       | Map of profiles to manage; empty map = nothing created  |


### Profile object fields


| Field           | Type     | Default                                                                                 | Description                                                              |
| --------------- | -------- | --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `name`          | `string` | required                                                                                | Display name in UEM                                                      |
| `import_id`     | `string` | `null`                                                                                  | `"<profile_id>:AppleOsX"` — adopt existing profile; omit to create fresh |
| `description`   | `string` | `"Restricts macOS device functionality, applications, sharing, and system preferences"` | Profile description in UEM                                               |
| `applications`  | `object` | `null`                                                                                  | Application and launch restrictions (see below)                          |
| `desktop`       | `object` | `null`                                                                                  | Desktop picture lock / path (see below)                                  |
| `functionality` | `object` | `null`                                                                                  | AirPrint / Content Caching / iCloud / Passwords / Spotlight (see below)  |
| `media`         | `object` | `null`                                                                                  | Media access, AirDrop, burn support (see below)                          |
| `preferences`   | `object` | `null`                                                                                  | System Preferences pane enable/disable toggles (see below)               |
| `sharing`       | `object` | `null`                                                                                  | Sharing services (Mail, Messages, AirDrop, etc.) (see below)             |
| `widgets`       | `object` | `null`                                                                                  | Notification Center widgets allow-list (see below)                       |


### `applications` block fields


| Field                                               | Type           | Description                                                         |
| --------------------------------------------------- | -------------- | ------------------------------------------------------------------- |
| `allow_application`                                 | `list(string)` | Applications permitted to launch                                    |
| `allow_folders`                                     | `list(string)` | Folders whose contents are permitted to launch                      |
| `disallow_folders`                                  | `list(string)` | Folders whose contents are blocked from launching                   |
| `restrict_which_applications_are_allowed_to_launch` | `bool`         | Enable Family Controls / launch restrictions                        |
| `app_store`                                         | `object`       | App Store restrictions (see below)                                  |
| `apple_music`                                       | `object`       | Apple Music restrictions (`allow_music_service`)                    |
| `camera`                                            | `object`       | Camera restrictions (`allow_use_of_built_in_camera`)                |
| `game_centre`                                       | `object`       | Game Center restrictions (see below)                                |
| `safari`                                            | `object`       | Safari restrictions (see below)                                     |


#### `applications.app_store` fields


| Field                                             | Type   | Description                                                            |
| ------------------------------------------------- | ------ | ---------------------------------------------------------------------- |
| `allow_app_store_app_adoption`                    | `bool` | Allow the App Store App Adoption                                       |
| `require_admin_password_to_install_or_update_app` | `bool` | Require admin password to install or update apps                       |
| `restrict_app_store_to_software_updates_only`     | `bool` | Restrict App Store to software updates only                            |


#### `applications.game_centre` fields


| Field                              | Type   | Description                                   |
| ---------------------------------- | ------ | --------------------------------------------- |
| `allow_adding_game_center_friends` | `bool` | Allow adding Game Center friends              |
| `allow_game_center_modification`   | `bool` | Allow Game Center account modifications       |
| `allow_multiplayer_gaming`         | `bool` | Allow multiplayer gaming                      |
| `allow_use_of_game_center`         | `bool` | Allow use of Game Center                      |


#### `applications.safari` fields


| Field                          | Type   | Description                                              |
| ------------------------------ | ------ | -------------------------------------------------------- |
| `allow_deprecated_web_kit_tls` | `bool` | Allow deprecated TLS 1.0/1.1 in Safari (macOS 10.15.4+)  |
| `allow_safari_auto_fill`       | `bool` | Allow Safari auto-fill                                   |


### `desktop` block fields


| Field                  | Type     | Description                                                        |
| ---------------------- | -------- | ------------------------------------------------------------------ |
| `desktop_picture_path` | `string` | Path for the desktop picture; blank locks the current picture      |
| `lock_desktop_picture` | `bool`   | Prevent the user from changing the desktop picture                 |


### `functionality` block fields


| Field             | Type     | Description                                             |
| ----------------- | -------- | ------------------------------------------------------- |
| `air_print`       | `object` | AirPrint restrictions (see below)                       |
| `content_caching` | `object` | `allow_content_caching` toggle                          |
| `icloud`          | `object` | iCloud service restrictions (see below)                 |
| `passwords`       | `object` | Password auto-fill / sharing restrictions (see below)   |
| `spotlight`       | `object` | `allow_spotlight_suggestions` toggle                    |


#### `functionality.air_print` fields


| Field                                     | Type   | Description                                                      |
| ----------------------------------------- | ------ | ---------------------------------------------------------------- |
| `allow_air_print`                         | `bool` | Allow AirPrint on macOS 10.13+                                   |
| `allow_air_print_ibeacon_discovery`       | `bool` | Allow iBeacon discovery of AirPrint printers on macOS 10.13+     |
| `force_air_print_trusted_tls_requirement` | `bool` | Require trusted certificates for TLS printing on macOS 10.13+    |


#### `functionality.icloud` fields


| Field                                          | Type   | Description                                                        |
| ---------------------------------------------- | ------ | ------------------------------------------------------------------ |
| `allow_air_print`                              | `bool` | Allow AirPrint                                                     |
| `allow_air_print_ibeacon_discovery`            | `bool` | Allow iBeacon discovery of AirPrint printers                       |
| `allow_cloud_desktop_and_documents`            | `bool` | Allow cloud Desktop & Documents sync                               |
| `allow_deprecated_web_kit_tls`                 | `bool` | Allow deprecated TLS 1.0/1.1 (macOS 10.15.4+)                      |
| `allow_icloud_fmm`                             | `bool` | Allow macOS Find My Mac iCloud service                             |
| `allow_icloud_address_book`                    | `bool` | Allow iCloud Address Book services                                 |
| `allow_icloud_btmm`                            | `bool` | Allow Back to My Mac iCloud service                                |
| `allow_icloud_bookmarks`                       | `bool` | Allow iCloud Bookmark sync                                         |
| `allow_icloud_calendar`                        | `bool` | Allow iCloud Calendar services                                     |
| `allow_icloud_documents_and_data`              | `bool` | Allow document / key-value syncing to iCloud                       |
| `allow_icloud_keychain_sync`                   | `bool` | Allow iCloud Keychain synchronization                              |
| `allow_icloud_mail`                            | `bool` | Allow Mail iCloud services                                         |
| `allow_icloud_notes`                           | `bool` | Allow iCloud Notes services                                        |
| `allow_icloud_reminders`                       | `bool` | Allow iCloud Reminder services                                     |
| `allow_password_auto_fill`                     | `bool` | Allow auto-filling of passwords                                    |
| `allow_password_proximity_requests`            | `bool` | Allow requesting passwords from nearby devices                     |
| `allow_password_sharing`                       | `bool` | Allow sharing of Wi-Fi passwords                                   |
| `allow_use_icloud_password_for_local_accounts` | `bool` | Allow use of iCloud password for local accounts                    |
| `force_air_print_trusted_tls_requirement`      | `bool` | Require trusted certificates for TLS printing                      |


#### `functionality.passwords` fields


| Field                               | Type   | Description                                    |
| ----------------------------------- | ------ | ---------------------------------------------- |
| `allow_password_auto_fill`          | `bool` | Allow auto-filling of passwords                |
| `allow_password_proximity_requests` | `bool` | Allow requesting passwords from nearby devices |
| `allow_password_sharing`            | `bool` | Allow sharing of Wi-Fi passwords               |


### `media` block fields


| Field                             | Type     | Description                                                                           |
| --------------------------------- | -------- | ------------------------------------------------------------------------------------- |
| `auto_eject_media`                | `bool`   | Eject media on logout                                                                 |
| `disk_media_cds`                  | `object` | CD access (see media access fields below)                                             |
| `disk_media_dvds`                 | `object` | DVD access                                                                            |
| `external_hard_disk_media_access` | `object` | External hard disk access                                                             |
| `hard_disk_dvd_ram`               | `object` | DVD-RAM access                                                                        |
| `hard_disk_images`                | `object` | Hard-disk-image access                                                                |
| `internal_hard_disk_media_access` | `object` | Internal hard disk access                                                             |
| `network_access`                  | `object` | `air_drop` toggle                                                                     |
| `recordable_disc`                 | `object` | `burn_support` nested media-access object                                             |


#### Media access fields (shared shape)

Used by every `disk_media_*`, `hard_disk_*`, `external_hard_disk_media_access`,
`internal_hard_disk_media_access`, and `recordable_disc.burn_support`:

| Field          | Type   | Description                                                     |
| -------------- | ------ | --------------------------------------------------------------- |
| `allow`        | `bool` | If `false`, the media is not mounted                            |
| `authenticate` | `bool` | If `true`, user must authenticate before the media is mounted   |
| `read_only`    | `bool` | If `true`, the media is mounted read-only                       |


### `preferences` block fields

Each of the following is a `bool` toggling whether the corresponding System
Preferences pane is enabled (combined with `preference_behavior` to form an
allow-list or disallow-list):

`accessibility`, `app_store`, `bluetooth`, `cds_and_dvds`, `date_and_time`,
`desktop_and_screen_saver`, `dictation_and_speech`, `displays`, `dock`,
`enabled_preference_panes`, `energy_saver`, `extensions`, `fibre_channel`,
`flash_player`, `general`, `icloud`, `ink`, `internet_accounts`, `keyboard`,
`language_and_text`, `mission_control`, `mobile_me`, `mouse`, `network`,
`notifications`, `parental_controls`, `print_and_scan`, `profiles`,
`security_and_privacy`, `sharing`, `software_update`, `sound`, `spotlight`,
`startup_disk`, `time_machine`, `trackpad`, `users_and_groups`, `xsan`.

Plus:

| Field                 | Type     | Description                                                             |
| --------------------- | -------- | ----------------------------------------------------------------------- |
| `preference_behavior` | `string` | Behavior of selected panes, e.g. `"allow"` or `"disallow"`              |


### `sharing` block fields


| Field                                         | Type   | Description                                 |
| --------------------------------------------- | ------ | ------------------------------------------- |
| `add_to_aperture`                             | `bool` | Enable Add to Aperture                      |
| `add_to_reading_list`                         | `bool` | Enable Add to Reading List                  |
| `add_to_iphoto`                               | `bool` | Enable Add to iPhoto                        |
| `air_drop`                                    | `bool` | Enable AirDrop                              |
| `automatically_enable_new_sharing_services`   | `bool` | Automatically enable new sharing services   |
| `facebook`                                    | `bool` | Enable Facebook                             |
| `mail`                                        | `bool` | Enable Mail                                 |
| `messages`                                    | `bool` | Enable Messages                             |
| `restrict_which_sharing_services_are_enabled` | `bool` | Enable restrictions for sharing services    |
| `sina_weibo`                                  | `bool` | Enable Sina Weibo                           |
| `twitter`                                     | `bool` | Enable Twitter                              |
| `video_services`                              | `bool` | Enable Video Services                       |


### `widgets` block fields


| Field                           | Type           | Description                                                                     |
| ------------------------------- | -------------- | ------------------------------------------------------------------------------- |
| `allow_only_configured_widgets` | `bool`         | Restrict Notification Center widgets to `allowed_widgets` only                  |
| `allowed_widgets`               | `list(string)` | Widget bundle IDs to allow. Unknown IDs return HTTP 422 `Invalid Widget Value`  |


`null` for any nested field means "leave UEM's default in place". Omitting a
whole sub-block (`applications`, `desktop`, `functionality`, `media`,
`preferences`, `sharing`, `widgets`) skips that payload section. If all seven
sub-blocks are `null`, no `restrictions` payload is sent to UEM.

## Outputs


| Output     | Type          | Description                                          |
| ---------- | ------------- | ---------------------------------------------------- |
| `profiles` | `map(object)` | Details of all managed profiles keyed by profile key |


Each entry includes: `id`, `name`, `uuid`, `import_id`, `platform`,
`org_group_id`, `assignment_type`, `profile_scope`, `is_active`, `description`,
and a full `restrictions` object reflecting the live values from UEM after
apply.

## Helper scripts


| Script                                                  | Description                                   |
| ------------------------------------------------------- | --------------------------------------------- |
| `../../../scripts/list-profiles.sh --platform AppleOsX` | List all macOS profiles in UEM with their IDs |

