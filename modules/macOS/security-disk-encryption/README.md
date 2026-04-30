# security-macOS-disk-encryption

> [!WARNING]
> **Import is not supported yet.** You cannot adopt existing disk encryption profiles from UEM with `import_id`. Use this module only to **create** new profiles. Steps below that describe import are documented for when that workflow is enabled.

Manages one or more Workspace ONE UEM FileVault 2 disk encryption profiles for
macOS devices. Profiles are declared as a map so you can manage any number in a
single module call — some imported from UEM, some created fresh — without
duplicating HCL.

## What it configures

- **FileVault 2** — enforcement, recovery type, user prompts, bypass limits
- **AirWatch enforcement** — recovery-key escrow, rotation, notifications
- **MCX** — destruction of the FileVault key on standby / hibernation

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
    name      = "macOS Disk Encryption (FileVault 2)"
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

**Step 4 — Generate a ready-to-paste tfvars block from state**

Print a `profiles` block in HCL format, with only non-null fields included:

```bash
terraform output -json profiles | jq -r '
  "profiles = {",
  (to_entries[] |
    "  \(.key) = {",
    "    name      = \"\(.value.name)\"",
    "    import_id = \"\(.value.import_id)\"",
    if .value.disk_encryption then
      (.value.disk_encryption | to_entries | map(select(.value != null))[] |
        "    \(.key) = {",
        (.value | to_entries | map(select(.value != null))[] |
          "      \(.key) = \(.value | @json)"),
        "    }")
    else empty end,
    "  }"
  ),
  "}"
'
```

Copy the output directly into `terraform.tfvars`. Null fields are omitted —
omitting them tells the provider not to send them, matching UEM's current
defaults.

**Step 5 — Verify no changes are detected**

```bash
terraform plan
```

Expected output: `No changes. Your infrastructure matches the configuration.`

If a diff appears, the UEM profile has settings not reflected in your tfvars.
Adjust the values to match, or let Terraform enforce your desired state.

---

### 2. Add a new profile alongside the imported one

Create a brand-new disk encryption profile in UEM while continuing to manage the
imported one.

**Step 1 — Add a second entry to `terraform.tfvars` (no `import_id`)**

```hcl
org_group_id = "117136"

profiles = {
  # Existing — already in state
  corporate = {
    name      = "macOS Disk Encryption (FileVault 2)"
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
  }

  # New — Terraform will create this in UEM
    kiosk = {
    name = "macOS Disk Encryption — Kiosk 2"
    airwatch = {
      store_key                                       = true
      use_intelligent_hub                             = true
      notify_user_for_encryption                      = true
      encryption_notification_title                   = "Disk Encryption Required"
      encryption_notification_message                 = "Your Mac must enable FileVault disk encryption to remain compliant. Please follow the prompts to continue."
      encryption_max_notify_attempts                  = 2
      encryption_notification_retry_interval_in_hours = 4
      encryption_action_after_last_notification       = 2
      enable_recovery_key                               = true
      recovery_key_notification_title                   = "Recovery Key Rotation"
      recovery_key_notification_message                 = "Your FileVault recovery key needs to be rotated. Please enter your password when prompted."
      recovery_key_notification_retry_interval_in_hours = 4
      recovery_key_prompt_title                         = "Enter your macOS password"
      recovery_key_prompt_message                       = "Enter your password to rotate the FileVault recovery key."
      recovery_key_success_title                        = "Recovery Key Rotated"
      recovery_key_success_message                      = "Your FileVault recovery key was rotated successfully."
      recovery_key_error_title                          = "Recovery Key Rotation Failed"
      recovery_key_error_message                        = "We couldn't rotate your FileVault recovery key. Please try again later."
      recovery_key_max_failure_count                    = 3
    }
    filevault2 = {
      enable                          = true
      recovery_type                   = 1 # Personal
      show_recovery_key               = false
      filevault_user                  = 1 # Current or Next Login User (required by UEM API)
      prompt_to_enable_filevault_at   = 3 # 1 = Both Login and Logout, 2 = Logout Only, 3 = Login Only (required by UEM API)
      number_of_times_user_can_bypass = 1 # required when prompt_to_enable_filevault_at is 1 or 3; -1 = unlimited
    }
  }
}
```

**Step 2 — Preview and apply**

```bash
terraform plan    # shows: 1 to add, 0 to change, 0 to destroy
terraform apply
```

Terraform creates `uem_profile.macos_disk_encryption["kiosk"]` in UEM and adds it
to state. The `corporate` profile is untouched.

**Step 3 — Confirm both are in state**

```bash
terraform output -json profiles | jq 'keys'
# ["corporate", "kiosk"]
```

---

### 3. Update one setting on one profile

Change a single disk-encryption field on one profile without touching the other.

**Step 1 — Edit only that entry in `terraform.tfvars`**

For example, enable `destroy_fv_key_on_standby` on `kiosk`:

```hcl
  kiosk = {
    name = "macOS Disk Encryption — Kiosk"
    airwatch = {
      store_key                                         = true
      use_intelligent_hub                               = true
      notify_user_for_encryption                        = true
      encryption_notification_title                     = "Disk Encryption Required"
      encryption_notification_message                   = "Your Mac must enable FileVault disk encryption to remain compliant."
      encryption_max_notify_attempts                    = 2
      encryption_notification_retry_interval_in_hours   = 4
      encryption_action_after_last_notification         = 1
      enable_recovery_key                               = true
      recovery_key_notification_title                   = "Recovery Key Rotation"
      recovery_key_notification_message                 = "Your FileVault recovery key needs to be rotated."
      recovery_key_notification_retry_interval_in_hours = 4
      recovery_key_prompt_title                         = "Enter your macOS password"
      recovery_key_prompt_message                       = "Enter your password to rotate the FileVault recovery key."
      recovery_key_success_title                        = "Recovery Key Rotated"
      recovery_key_success_message                      = "Your FileVault recovery key was rotated successfully."
      recovery_key_error_title                          = "Recovery Key Rotation Failed"
      recovery_key_error_message                        = "We couldn't rotate your FileVault recovery key. Please try again later."
      recovery_key_max_failure_count                    = 3
    }
    filevault2 = {
      enable            = true
      recovery_type     = 1
      show_recovery_key = false
    }
    mcx = {
      destroy_fv_key_on_standby = true   # added
    }
  }
```

Leave the `corporate` block exactly as-is.

**Step 2 — Preview the diff**

```bash
terraform plan
```

Expected output: `1 to change` — only
`uem_profile.macos_disk_encryption["kiosk"]` is updated. The `corporate` profile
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
    name      = "macOS Disk Encryption (FileVault 2)"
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
`uem_profile.macos_disk_encryption["kiosk"]`. The `corporate` profile shows no
changes.

**Step 3 — Apply**

```bash
terraform apply
```

`kiosk` is deleted from UEM. `corporate` is untouched.

**Alternative — remove from state only (keep in UEM)**

If you want Terraform to stop managing a profile without deleting it from UEM:

```bash
terraform state rm 'uem_profile.macos_disk_encryption["kiosk"]'
```

Then remove the `kiosk` block from `terraform.tfvars`. The profile remains in
UEM unmanaged.

---

## Conditional required fields (UEM API rules)

The UEM API enforces dependencies between fields. Turning a toggle on without
its companion values (or omitting required keys) returns HTTP 400 / 422.
Follow these rules when authoring `terraform.tfvars`:

### `filevault2` block is required on create

The UEM API requires `FileVaultUser` **and** `PromptToEnableFileVaultAt` to be
set when creating a macOS disk-encryption profile. If you omit them, create
fails with `400 Invalid input - FileVaultUser` or
`400 Invalid input - PromptToEnableFileVaultAt`. At minimum, include:

```hcl
filevault2 = {
  enable                          = true
  recovery_type                   = 1   # 1 = Personal, 2 = Institutional, 3 = Personal + Corporate
  filevault_user                  = 1   # 1 = Current or Next Login User, 2 = Specific User
  prompt_to_enable_filevault_at   = 3   # 1 = Both Login and Logout, 2 = Logout Only, 3 = Login Only
  number_of_times_user_can_bypass = -1  # required when prompt_to_enable_filevault_at is 1 or 3; -1 = unlimited
}
```

If `filevault_user = 2`, also set `username` to an Open Directory account.
If `prompt_to_enable_filevault_at` is `1` (Both) or `3` (Login Only),
`number_of_times_user_can_bypass` must be set (`-1` = unlimited, or any
non-negative integer).

### `use_intelligent_hub` gates two toggles

Both of the following require `use_intelligent_hub = true`; otherwise UEM
rejects them:

- `notify_user_for_encryption`
- `enable_recovery_key`

### `notify_user_for_encryption = true` requires

| Field                                             | Example                                 |
| ------------------------------------------------- | --------------------------------------- |
| `encryption_notification_title`                   | `"Disk Encryption Required"`            |
| `encryption_notification_message`                 | `"Your Mac must enable FileVault..."`   |
| `encryption_max_notify_attempts`                  | `2`                                     |
| `encryption_notification_retry_interval_in_hours` | `4`                                     |
| `encryption_action_after_last_notification`       | `1` (Force Logout) or `2` (Do Nothing)  |

### `enable_recovery_key = true` requires

| Field                                               | Example                                       |
| --------------------------------------------------- | --------------------------------------------- |
| `recovery_key_notification_title`                   | `"Recovery Key Rotation"`                     |
| `recovery_key_notification_message`                 | `"Your FileVault recovery key needs..."`      |
| `recovery_key_notification_retry_interval_in_hours` | `4`                                           |
| `recovery_key_prompt_title`                         | `"Enter your macOS password"`                 |
| `recovery_key_prompt_message`                       | `"Enter your password to rotate..."`          |
| `recovery_key_success_title`                        | `"Recovery Key Rotated"`                      |
| `recovery_key_success_message`                      | `"Your FileVault recovery key was rotated."`  |
| `recovery_key_error_title`                          | `"Recovery Key Rotation Failed"`              |
| `recovery_key_error_message`                        | `"We couldn't rotate your recovery key."`     |
| `recovery_key_max_failure_count`                    | `3`                                           |

### Minimal working example with notifications + recovery key

```hcl
airwatch = {
  store_key                                         = true
  use_intelligent_hub                               = true

  # Encryption-notification bundle
  notify_user_for_encryption                        = true
  encryption_notification_title                     = "Disk Encryption Required"
  encryption_notification_message                   = "Your Mac must enable FileVault disk encryption to remain compliant."
  encryption_max_notify_attempts                    = 2
  encryption_notification_retry_interval_in_hours   = 4
  encryption_action_after_last_notification         = 1

  # Recovery-key bundle
  enable_recovery_key                               = true
  recovery_key_notification_title                   = "Recovery Key Rotation"
  recovery_key_notification_message                 = "Your FileVault recovery key needs to be rotated."
  recovery_key_notification_retry_interval_in_hours = 4
  recovery_key_prompt_title                         = "Enter your macOS password"
  recovery_key_prompt_message                       = "Enter your password to rotate the FileVault recovery key."
  recovery_key_success_title                        = "Recovery Key Rotated"
  recovery_key_success_message                      = "Your FileVault recovery key was rotated successfully."
  recovery_key_error_title                          = "Recovery Key Rotation Failed"
  recovery_key_error_message                        = "We couldn't rotate your FileVault recovery key. Please try again later."
  recovery_key_max_failure_count                    = 3
}
```

### Minimal example *without* notifications

If you don't want user-facing prompts, leave every notification / recovery-key
field unset and keep the two toggles off:

```hcl
airwatch = {
  store_key           = true
  use_intelligent_hub = true
  # notify_user_for_encryption omitted (defaults to false)
  # enable_recovery_key        omitted (defaults to false)
}
```

---

## Variable reference


| Variable       | Type          | Required | Description                                             |
| -------------- | ------------- | -------- | ------------------------------------------------------- |
| `org_group_id` | `string`      | Yes      | UEM organization group ID for all profiles in this call |
| `profiles`     | `map(object)` | No       | Map of profiles to manage; empty map = nothing created  |


### Profile object fields


| Field         | Type     | Default                                              | Description                                                              |
| ------------- | -------- | ---------------------------------------------------- | ------------------------------------------------------------------------ |
| `name`        | `string` | required                                             | Display name in UEM                                                      |
| `import_id`   | `string` | `null`                                               | `"<profile_id>:AppleOsX"` — adopt existing profile; omit to create fresh |
| `description` | `string` | `"Enforces FileVault 2 disk encryption on macOS devices"` | Profile description in UEM                                               |
| `airwatch`    | `object` | `null`                                               | AirWatch enforcement / escrow / notification settings (see below)        |
| `filevault2`  | `object` | `null`                                               | FileVault 2 policy (see below)                                           |
| `mcx`         | `object` | `null`                                               | MCX settings (see below)                                                 |


### `airwatch` block fields


| Field                                               | Type     | Description                                                        |
| --------------------------------------------------- | -------- | ------------------------------------------------------------------ |
| `store_key`                                         | `bool`   | Store the recovery key in AirWatch                                 |
| `rotate_key_after`                                  | `number` | Days until the recovery key rotates                                |
| `use_intelligent_hub`                               | `bool`   | Use Intelligent Hub for enforcement                                |
| `notify_user_for_encryption`                        | `bool`   | Notify user if encryption is disabled                              |
| `encryption_notification_title`                     | `string` | Title for the encryption notification (max 29 chars)               |
| `encryption_notification_message`                   | `string` | Message for the encryption notification                            |
| `encryption_max_notify_attempts`                    | `number` | Max times to show the encryption notification                      |
| `encryption_notification_retry_interval_in_hours`   | `number` | Retry interval in hours between notification dismissals            |
| `encryption_action_after_last_notification`         | `number` | Action after last notification: `1` = Force Logout, `2` = Do Nothing |
| `enable_recovery_key`                               | `bool`   | Prompt user password to rotate recovery key                        |
| `recovery_key_notification_title`                   | `string` | Title for rotating recovery key notification (max 29 chars)        |
| `recovery_key_notification_message`                 | `string` | Message for rotating recovery key notification                     |
| `recovery_key_notification_retry_interval_in_hours` | `number` | Retry interval in hours for recovery key notification              |
| `recovery_key_prompt_title`                         | `string` | Prompt title for rotating recovery key (max 50 chars)              |
| `recovery_key_prompt_message`                       | `string` | Prompt message (max 150 chars)                                     |
| `recovery_key_success_title`                        | `string` | Success title after rotation (max 50 chars)                        |
| `recovery_key_success_message`                      | `string` | Success message (max 150 chars)                                    |
| `recovery_key_error_title`                          | `string` | Error title on rotation failure (max 50 chars)                     |
| `recovery_key_error_message`                        | `string` | Error message (max 150 chars)                                      |
| `recovery_key_max_failure_count`                    | `number` | Max retries for recovery key rotation on failure                   |


### `filevault2` block fields


| Field                              | Type     | Description                                                                     |
| ---------------------------------- | -------- | ------------------------------------------------------------------------------- |
| `enable`                           | `bool`   | Enforce disk encryption via FileVault 2                                         |
| `show_recovery_key`                | `bool`   | Show the personal recovery key to the user                                      |
| `recovery_type`                    | `number` | `1` = Personal, `2` = Institutional, `3` = Personal and Corporate               |
| `filevault_enterprise_certificate` | `string` | Certificate name from a credential payload for institutional recovery           |
| `filevault_user`                   | `number` | User type added to FileVault: `1` = Current or Next Login User, `2` = Specific User |
| `username`                         | `string` | Open Directory username for FileVault (when `filevault_user = 2`)               |
| `prompt_to_enable_filevault_at`    | `number` | `1` = Both Login and Logout, `2` = Logout Only, `3` = Login Only                |
| `number_of_times_user_can_bypass`  | `number` | Number of times user can bypass the FileVault prompt (`-1` for unlimited)       |


### `mcx` block fields


| Field                       | Type   | Description                                  |
| --------------------------- | ------ | -------------------------------------------- |
| `destroy_fv_key_on_standby` | `bool` | Require user to unlock disk after hibernation |


`null` for any nested field means "leave UEM's default in place". Omitting a
whole sub-block (`airwatch`, `filevault2`, `mcx`) skips that payload section.
If all three sub-blocks are `null`, no `disk_encryption` payload is sent to UEM.

## Outputs


| Output     | Type          | Description                                          |
| ---------- | ------------- | ---------------------------------------------------- |
| `profiles` | `map(object)` | Details of all managed profiles keyed by profile key |


Each entry includes: `id`, `name`, `uuid`, `import_id`, `platform`,
`org_group_id`, `assignment_type`, `profile_scope`, `is_active`, `description`,
and a full `disk_encryption` object reflecting the live values from UEM after
apply.

## Helper scripts


| Script                                                  | Description                                   |
| ------------------------------------------------------- | --------------------------------------------- |
| `../../../scripts/list-profiles.sh --platform AppleOsX` | List all macOS profiles in UEM with their IDs |

