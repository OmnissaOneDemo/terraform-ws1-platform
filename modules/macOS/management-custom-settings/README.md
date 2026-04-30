# management-macOS-custom-settings

Manages one or more Workspace ONE UEM **custom settings** profiles for macOS
(`AppleOsX`). 

Profiles are declared as a map so you can manage any number in a single module call —  
some imported from UEM, some created fresh — without duplicating HCL.

## What it configures

Deploys arbitrary XML/plist configuration payloads to macOS devices when
built-in payload types are not enough, for example:

- Screen saver settings (`com.apple.screensaver`)
- Login window customization (`com.apple.loginwindow`)
- Other MDM-supported preference domains

Each map entry is one UEM profile; each profile can include one or more
`custom_settings` payloads in `custom_settings_list`.

## Prerequisites

- Workspace ONE UEM tenant with API access
- Organization group ID where profiles will be assigned
- Valid XML/plist `<dict>` (or equivalent) payloads per UEM requirements

---

## Workflow

### 1. Import an existing profile — verify no change is detected

**Step 1 — Find the profile ID**

```bash
../../../scripts/list-profiles.sh --platform AppleOsX
```

**Step 2 — Add the profile to `terraform.tfvars` (root)**

```hcl
profiles = {
  screensaver = {
    name      = "Custom Settings"
    import_id = "123456:AppleOsX"
  }
}
```

**Step 3 — Apply**

```bash
terraform apply
```

(`terraform init` is not required while the `omnissa/uem` provider is loaded
via `dev_overrides` from the repo-root `dev.tfrc`.)

Terraform reads the live profile from UEM and saves it to state.

**Step 4 — Generate a ready-to-paste tfvars block from state**

Run this command against `terraform.tfstate` to print a `profiles` block in HCL
format. The `custom_settings` payload is emitted as a JSON-encoded quoted
string (HCL accepts the same `\n` / `\"` / `\\` escapes as JSON) so embedded
XML round-trips byte-for-byte and `terraform plan` reports no changes.

```bash
jq -r '
  .outputs.profiles.value as $p |
  "profiles = {",
  ($p | to_entries[] |
    "  \(.key) = {",
    "    name      = \"\(.value.name)\"",
    "    import_id = \"\(.value.import_id)\"",
    (if (.value.description // "") != "" then
      "    description = \(.value.description | tojson)"
     else empty end),
    (if (.value.custom_settings_list | length) > 0 then
      ("    custom_settings_list = ["),
      (.value.custom_settings_list[] |
        "      {",
        "        custom_settings = \(.custom_settings | tojson)",
        "      },"),
      ("    ]")
     else empty end),
    "  }"
  ),
  "}"
' terraform.tfstate
```

> **Why not a heredoc?** `<<-EOT` strips the minimum common leading whitespace
> from every line, which silently rewrites payloads whose original indentation
> is uneven (very common with plist `<dict>` blocks). A `tojson`-encoded string
> preserves the exact bytes from state, so the next `terraform plan` is a
> true no-op.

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

### 2. Add a new profile alongside an imported one

Store the XML/plist payload in a file under the module directory (recommended)
and reference it from `terraform.tfvars`. Paths are resolved relative to the
module directory (`modules/macOS/management-custom-settings/`), so the same
tfvars works regardless of where you run `terraform` from.

**Layout**

```
modules/macOS/management-custom-settings/
├── terraform.tfvars
└── payloads/
    └── login-window.plist
```

`**payloads/login-window.plist**`

```xml
<dict>
  <key>PayloadType</key>
  <string>com.apple.loginwindow</string>
  <key>PayloadVersion</key>
  <integer>1</integer>
</dict>
```

`**terraform.tfvars**` — add another key **without** `import_id`:

```hcl
profiles = {
  screensaver = { /* ... imported ... */ }

  loginwindow = {
    name        = "macOS Custom — Login Window"
    description = "Login window customization"
    custom_settings_list = [
      { custom_settings_file = "payloads/login-window.plist" }
    ]
  }
}
```

Inline XML is still supported via `custom_settings = "<dict>...</dict>"` on
the same entry — set **exactly one** of `custom_settings` or
`custom_settings_file`.

```bash
terraform plan   # expect 1 to add
terraform apply
```

---

### 3. Update one profile only

sChange a single map entry (e.g. adjust XML or `description`). `terraform plan`
should show **one** `uem_profile.macos_custom_settings["<key>"]` change.

---

### 4. Remove one profile from management

Delete that key from `custom_settings_profiles` and apply. Terraform destroys
only that resource.

**Stop managing without deleting in UEM:**

```bash
terraform state rm 'module.management-macOS-custom-settings[0].uem_profile.macos_custom_settings["loginwindow"]'
```

Then remove the block from tfvars.

---

## Variable reference


| Variable       | Type          | Required | Description                              |
| -------------- | ------------- | -------- | ---------------------------------------- |
| `org_group_id` | `string`      | Yes      | UEM organization group ID                |
| `profiles`     | `map(object)` | No       | Map of profiles; empty = nothing created |


### Profile object fields


| Field                  | Type           | Description                                                                                                                                                                 |
| ---------------------- | -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `name`                 | `string`       | Display name in UEM                                                                                                                                                         |
| `import_id`            | `string`       | `"<profile_id>:AppleOsX"` — adopt existing; omit to create                                                                                                                  |
| `description`          | `string`       | Optional profile description                                                                                                                                                |
| `custom_settings_list` | `list(object)` | Payloads; omit or `[]` for none (null in API). Each entry sets exactly one of `custom_settings` (inline XML string) or `custom_settings_file` (path relative to module dir) |


## Outputs


| Output     | Type          | Description                                                                              |
| ---------- | ------------- | ---------------------------------------------------------------------------------------- |
| `profiles` | `map(object)` | Per-key: `id`, `name`, `uuid`, `import_id`, `platform`, metadata, `custom_settings_list` |


## Helper scripts


| Script                                                  | Description            |
| ------------------------------------------------------- | ---------------------- |
| `../../../scripts/list-profiles.sh --platform AppleOsX` | List macOS profile IDs |


## Root wiring

Enable with `include_macos_custom_settings = true` and set
`[custom_settings_profiles](../../../variables.tf)`. Outputs:
`[custom_settings_profiles](../../../outputs.tf)`.

---

## Troubleshooting: `terraform plan` does not show an import

Imports are driven by the root `[import.tf](../../../import.tf)` `import` block
with `for_each`. Nothing will appear in the plan unless **all** of the following
are true:

1. **Run from the repository root** — `import.tf` lives next to `main.tf`. If
  you run `terraform plan` inside `modules/macOS/management-custom-settings`,
   Terraform never loads the root import blocks.
2. `**include_macos_custom_settings = true`** — The module uses
  `count = var.include_macos_custom_settings ? 1 : 0`. If this is `false`, the
   import block’s `for_each` is empty and `module.management-macOS-custom-settings[0]`
   is not created, so **no import actions** are planned. Root `variables.tf`
   enforces: if `custom_settings_profiles` is non-empty, the include flag must
   be `true`.
3. `**import_id` is set on each profile you want to import** — Use
  `import_id = "<profile_id>:AppleOsX"` (numeric ID from UEM / `list-profiles.sh`).
   Omit `import_id` only for brand-new profiles to be created by Terraform.
4. **Those addresses are not already in state** — After a successful import and
  apply, the next `plan` will not show “import” again (only normal create/update
   if config drifts). Check with:
   `terraform state list | grep macos_custom_settings`
5. **Terraform ≥ 1.5** — Declarative `import` blocks require a recent Terraform
  CLI (`terraform version`).

