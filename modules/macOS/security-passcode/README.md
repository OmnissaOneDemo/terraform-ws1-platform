# security-macOS-passcode

Manages one or more Workspace ONE UEM passcode policy profiles for macOS devices.
Profiles are declared as a map so you can manage any number in a single module call —
some imported from UEM, some created fresh — without duplicating HCL.

## What it configures

- **Assignment** — optional per-profile `assigned_smart_groups` / `excluded_smart_groups` (UEM Smart Group IDs as strings). Discover IDs with the [`list-smart-groups`](../../list-smart-groups) helper module; each `profiles` key can use different groups.
- Passcode complexity (alphanumeric, minimum length, complex characters)
- Passcode lifecycle (maximum age, history)
- Lock behavior (auto-lock timeout, grace period)
- Security policy (max failed attempts, failed login reset timer)

## Prerequisites

- Workspace ONE UEM tenant with API access
- Organization group ID where profiles will be assigned
- Provider credentials set via environment variables (see `providers.tf`)
- UEM console access to look up profile IDs and current settings
- To pick **Smart Group IDs** for `assigned_smart_groups` / `excluded_smart_groups`, run the **`list-smart-groups`** helper (see [Smart group IDs](#smart-group-ids) below)

---

## Smart group IDs

Profiles can target different Smart Groups per entry in `profiles` using `assigned_smart_groups` and `excluded_smart_groups` (lists of numeric IDs as **strings**, e.g. `"32325"`).

From this directory (`modules/macOS/security-passcode`), use the shared helper module:

```bash
cd ../../list-smart-groups
terraform apply -var 'org_group_id=<your_org_group_id>'
```

(`terraform init` is not required — the `omnissa/uem` provider is loaded via
`dev_overrides` from the repo-root `dev.tfrc`.)

Optional filter:

```bash
terraform apply -var 'org_group_id=<your_org_group_id>' -var 'name_filter=macOS'
```

Copy each **`smart_group_id`** from the output into `terraform.tfvars` as strings:

```hcl
profiles = {
  corporate = {
    name                  = "macOS Passcode Policy"
    assigned_smart_groups = ["32325", "44100"] # inclusion — devices in these groups get the profile
    # excluded_smart_groups = ["999"]          # optional — exclude devices in these groups
  }
}
```

Omit both attributes (or use `[]`) when you are not managing assignment via this module.

---

## Workflow

### 1. Import an existing profile — verify no change is detected

Adopt a profile that already exists in UEM into Terraform state, then confirm
Terraform sees it as up-to-date.

**Step 1 — Find the profile ID**

```bash
../../../scripts/list-profiles.sh --platform AppleOsX
```

Note the numeric ID (e.g. `209562`).

**Step 2 — Add the profile to `terraform.tfvars`**

```hcl
org_group_id = "117136"

profiles = {
  corporate = {
    name      = "macOS Passcode Policy"
    import_id = "209562:AppleOsX"   # triggers import on first apply
    # optional: set after listing IDs (see Smart group IDs above)
    # assigned_smart_groups = ["32325"]
  }
}
```

**Step 3 — Apply (import happens here)**

```bash
terraform apply
```

`terraform init` is not required while the `omnissa/uem` provider is loaded
via `dev_overrides` (see the repo-root README).

Terraform reads the live profile from UEM and saves it to state.

**Step 4 — Generate a ready-to-paste tfvars block from state**

Run this command to print a `profiles` block in HCL format, with non-null
passcode fields and any `assigned_smart_groups` / `excluded_smart_groups` lists included:

```bash
terraform output -json profiles | jq -r '
  "profiles = {",
  (to_entries[] | 
    "  \(.key) = {",
    "    name      = \"\(.value.name)\"",
    "    import_id = \"\(.value.import_id)\"",
    (if ((.value.assigned_smart_groups // []) | length) > 0 then "    assigned_smart_groups = " + (.value.assigned_smart_groups | @json) else empty end),
    (if ((.value.excluded_smart_groups // []) | length) > 0 then "    excluded_smart_groups = " + (.value.excluded_smart_groups | @json) else empty end),
    if .value.passcode then
      (.value.passcode | to_entries | map(select(.value != null)) |
       .[] | "    \(.key) = \(.value)")
    else empty end,
    "  }"
  ),
  "}"
'
```

Example output:

```hcl
profiles = {
  corporate = {
    name = "macOS Passcode Policy"
    import_id = "209562:AppleOsX"
    assigned_smart_groups = ["32325"]
    require_passcode_on_device = true
    allow_simple_value = false
    require_alphanumeric_value = false
    minimum_passcode_length = 8
    max_failed_attempts = 10
  }
}
```

The output is unaligned (single space around `=`); run it through
`terraform fmt` after pasting if you want canonical alignment.

Copy the output directly into `terraform.tfvars`. Null fields are omitted automatically —
omitting them tells the provider not to send them, matching UEM's current defaults.

**Step 5 — Verify no changes are detected**

```bash
terraform plan
```

Expected output: `No changes. Your infrastructure matches the configuration.`

If a diff appears, the UEM profile has settings not reflected in your tfvars.
Adjust the values to match, or let Terraform enforce your desired state.

---

### 2. Add a new profile alongside the imported one

Create a brand-new passcode profile in UEM while continuing to manage the imported one.

**Step 1 — Add a second entry to `terraform.tfvars` (no `import_id`)**

```hcl
org_group_id = "117136"

profiles = {
  # Existing — already in state
  corporate = {
    name      = "macOS Passcode Policy"
    import_id = "209562:AppleOsX"
    assigned_smart_groups = ["32325"]
    require_passcode_on_device = true
    minimum_passcode_length    = 8
    max_failed_attempts        = 10
    # ... other settings ...
  }

  # New — Terraform will create this in UEM (different Smart Groups than corporate)
  kiosk = {
    name                       = "macOS Passcode — Kiosk"
    assigned_smart_groups      = ["44100"]
    require_passcode_on_device = true
    allow_simple_value         = true
    minimum_passcode_length    = 4
    max_failed_attempts        = 5
  }
}
```

**Step 2 — Preview and apply**

```bash
terraform plan    # shows: 1 to add, 0 to change, 0 to destroy
terraform apply
```

Terraform creates `uem_profile.macos_passcode["kiosk"]` in UEM and adds it to state.
The `corporate` profile is untouched.

**Step 3 — Confirm both are in state**

```bash
terraform output -json profiles | jq 'keys'
# ["corporate", "kiosk"]
```

---

### 3. Update one setting on one profile

Change a single passcode field on one profile without touching the other.

**Step 1 — Edit only that entry in `terraform.tfvars`**

For example, tighten `max_failed_attempts` on `kiosk` from `5` to `3`:

```hcl
  kiosk = {
    name                       = "macOS Passcode — Kiosk"
    require_passcode_on_device = true
    allow_simple_value         = true
    minimum_passcode_length    = 4
    max_failed_attempts        = 3   # changed from 5
  }
```

Leave the `corporate` block exactly as-is.

**Step 2 — Preview the diff**

```bash
terraform plan
```

Expected output: `1 to change` — only `uem_profile.macos_passcode["kiosk"]` is updated.
The `corporate` profile shows no changes.

**Step 3 — Apply**

```bash
terraform apply
```

UEM receives the update for `kiosk` only.

---

### 4. Delete one profile, keep the other

Remove a single profile from UEM while leaving the remaining ones in place.

**Step 1 — Remove the entry from `terraform.tfvars`**

Delete the block for the profile you want to remove:

```hcl
profiles = {
  corporate = {
    name      = "macOS Passcode Policy"
    import_id = "209562:AppleOsX"
    # ...
  }
  # kiosk block removed
}
```

**Step 2 — Preview**

```bash
terraform plan
```

Expected output: `1 to destroy` — only `uem_profile.macos_passcode["kiosk"]`.
The `corporate` profile shows no changes.

**Step 3 — Apply**

```bash
terraform apply
```

`kiosk` is deleted from UEM. `corporate` is untouched.

**Alternative — remove from state only (keep in UEM)**

If you want Terraform to stop managing a profile without deleting it from UEM:

```bash
terraform state rm 'uem_profile.macos_passcode["kiosk"]'
```

Then remove the `kiosk` block from `terraform.tfvars`. The profile remains in UEM unmanaged.

---

## Variable reference


| Variable       | Type          | Required | Description                                             |
| -------------- | ------------- | -------- | ------------------------------------------------------- |
| `org_group_id` | `string`      | Yes      | UEM organization group ID for all profiles in this call |
| `profiles`     | `map(object)` | No       | Map of profiles to manage; empty map = nothing created  |


### Profile object fields


| Field                                  | Type           | Default  | Description                                                              |
| -------------------------------------- | -------------- | -------- | ------------------------------------------------------------------------ |
| `name`                                 | `string`       | required | Display name in UEM                                                      |
| `import_id`                            | `string`       | `null`   | `"<profile_id>:AppleOsX"` — adopt existing profile; omit to create fresh |
| `assignment_type`                      | `string`       | `null`   | `Auto` or `Optional`; defaults to `Auto` in the module                   |
| `assigned_smart_groups`                | `list(string)` | `null`   | Smart Group IDs (strings) to assign; omit or `[]` to leave unmanaged    |
| `excluded_smart_groups`                | `list(string)` | `null`   | Smart Group IDs (strings) to exclude                                     |
| `require_passcode_on_device`           | `bool`         | `null`   | Require a passcode on the device                                         |
| `allow_simple_value`                   | `bool`         | `null`   | Allow simple passcode values                                             |
| `require_alphanumeric_value`           | `bool`         | `null`   | Require alphanumeric passcode                                            |
| `minimum_passcode_length`              | `number`       | `null`   | Minimum passcode length                                                  |
| `minimum_number_of_complex_characters` | `string`       | `null`   | Minimum complex characters                                               |
| `maximum_passcode_age`                 | `string`       | `null`   | Maximum passcode age in days                                             |
| `auto_lock`                            | `string`       | `null`   | Auto-lock timeout in minutes                                             |
| `grace_period`                         | `number`       | `null`   | Grace period before requiring passcode (minutes)                         |
| `max_failed_attempts`                  | `number`       | `null`   | Max failed attempts before device wipe                                   |
| `pin_history`                          | `number`       | `null`   | Number of previous PINs remembered                                       |
| `minutes_until_failed_login_reset`     | `number`       | `null`   | Minutes until failed login counter resets                                |


`null` for any passcode field means "leave UEM's default in place".
If all passcode fields are `null`, no passcode payload is sent to UEM.
For Smart Group assignment, omit `assigned_smart_groups` and `excluded_smart_groups` (or leave them unset) when you do not want Terraform to manage those lists for that profile.

## Outputs


| Output     | Type          | Description                                          |
| ---------- | ------------- | ---------------------------------------------------- |
| `profiles` | `map(object)` | Details of all managed profiles keyed by profile key |


Each entry includes: `id`, `name`, `uuid`, `import_id`, `platform`, `org_group_id`,
`assignment_type`, `profile_scope`, `is_active`, `assigned_smart_groups`, `excluded_smart_groups`,
and a full `passcode` object reflecting the live values from UEM after apply.

## Helper scripts


| Script                                                  | Description                                   |
| ------------------------------------------------------- | --------------------------------------------- |
| `../../../scripts/list-profiles.sh --platform AppleOsX` | List all macOS profiles in UEM with their IDs |
| `../../list-smart-groups` (Terraform module)            | List Smart Groups and IDs for assignment fields — run `terraform apply -var 'org_group_id=…'` from that directory |


See [`modules/list-smart-groups/README.md`](../../list-smart-groups/README.md) for filters and sample output.


