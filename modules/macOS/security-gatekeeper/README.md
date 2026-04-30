# security-macOS-gatekeeper

Manages one or more Workspace ONE UEM macOS Security & Privacy profiles
(called `GateKeeper` in the WS1 API). Profiles are declared as a map so you
can manage any number in a single module call — some imported from UEM, some
created fresh — without duplicating HCL.

## What it configures

- Auto-unlock with Apple Watch (`allow_auto_unlock`)
- Touch ID for unlock (`allow_fingerprint_for_unlock`)
- Activity continuation / Handoff (`allow_handoff`)
- Screen capture and screen recording (`allow_screen_capture`)
- macOS software update deferral (`enable_software_update_delay`)
- App software update deferral (`enable_app_software_update_delay`)
- Number of days updates are deferred (`enforced_software_update_delay`)

## Prerequisites

- Workspace ONE UEM tenant with API access
- Organization group ID where profiles will be assigned
- Provider credentials set via environment variables (see `providers.tf`)
- UEM console access to look up profile IDs and current settings

---

## Workflow

### 1. Import an existing profile — verify no change is detected

**Step 1 — Find the profile ID**

```bash
../../../scripts/list-profiles.sh --platform AppleOsX
```

**Step 2 — Add the profile to `terraform.tfvars`**

```hcl
org_group_id = "117136"

profiles = {
  corporate = {
    name      = "macOS Security & Privacy"
    import_id = "219874:AppleOsX"
  }
}
```

**Step 3 — Apply**

```bash
terraform apply
```

(`terraform init` is not required while the `omnissa/uem` provider is loaded
via `dev_overrides` from the repo-root `dev.tfrc`.)

**Step 4 — Generate a ready-to-paste tfvars block from state**

```bash
terraform output -json profiles | jq -r '
  "profiles = {",
  (to_entries[] |
    "  \(.key) = {",
    "    name      = \"\(.value.name)\"",
    "    import_id = \"\(.value.import_id)\"",
    if .value.gatekeeper then
      (.value.gatekeeper | to_entries | map(select(.value != null)) |
       .[] | "    \(.key) = \(.value)")
    else empty end,
    "  }"
  ),
  "}"
'
```

**Step 5 — Verify no changes are detected**

```bash
terraform plan
```

Expected: `No changes. Your infrastructure matches the configuration.`

---

### 2. Add a new profile alongside the imported one

```hcl
profiles = {
  corporate = {
    name      = "macOS Security & Privacy"
    import_id = "219874:AppleOsX"
    allow_screen_capture = true
  }

  kiosk = {
    name                 = "macOS Security & Privacy — Kiosk"
    allow_screen_capture = false
    allow_handoff        = false
  }
}
```

`terraform plan` shows `1 to add`; `terraform apply` creates the new profile.

### 3. Update one setting on one profile

Edit only that entry in `terraform.tfvars` and run `terraform apply` — only
the changed profile is updated.

### 4. Delete one profile, keep the other

Remove the entry from `terraform.tfvars` and run `terraform apply` — the
removed entry is destroyed in UEM; the rest are untouched. To stop managing
a profile without deleting it:

```bash
terraform state rm 'uem_profile.macos_gatekeeper["kiosk"]'
```

---

## Variable reference

| Variable       | Type          | Required | Description                                             |
| -------------- | ------------- | -------- | ------------------------------------------------------- |
| `org_group_id` | `string`      | Yes      | UEM organization group ID for all profiles in this call |
| `profiles`     | `map(object)` | No       | Map of profiles to manage; empty map = nothing created  |

### Profile object fields

| Field                              | Type     | Default  | Description                                                              |
| ---------------------------------- | -------- | -------- | ------------------------------------------------------------------------ |
| `name`                             | `string` | required | Display name in UEM                                                      |
| `import_id`                        | `string` | `null`   | `"<profile_id>:AppleOsX"` — adopt existing profile; omit to create fresh |
| `allow_auto_unlock`                | `bool`   | `null`   | Allow auto-unlock with Apple Watch (UEM default: `true`)                 |
| `allow_fingerprint_for_unlock`     | `bool`   | `null`   | Allow Touch ID for unlock (UEM default: `true`)                          |
| `allow_handoff`                    | `bool`   | `null`   | Allow Handoff continuity (UEM default: `true`)                           |
| `allow_screen_capture`             | `bool`   | `null`   | Allow screenshots and screen recording (UEM default: `true`)             |
| `enable_app_software_update_delay` | `bool`   | `null`   | Defer app software updates (UEM default: `false`)                        |
| `enable_software_update_delay`     | `bool`   | `null`   | Defer macOS software updates (UEM default: `false`)                      |
| `enforced_software_update_delay`   | `number` | `null`   | Days to defer updates (UEM materializes `30` once a delay toggle is on)  |

`null` for any policy field means "leave UEM's default in place". If all
fields are `null`, no GateKeeper payload is sent on create.

> **Note** — `enforced_software_update_delay` is sticky: once written to UEM
> it persists even if you later disable both delay toggles. Setting the value
> while toggles are off is accepted but has no enforcement effect.

## Outputs

| Output     | Type          | Description                                          |
| ---------- | ------------- | ---------------------------------------------------- |
| `profiles` | `map(object)` | Details of all managed profiles keyed by profile key |

Each entry includes: `id`, `name`, `uuid`, `import_id`, `platform`,
`org_group_id`, `assignment_type`, `profile_scope`, `is_active`, and a full
`gatekeeper` object reflecting the live values from UEM after apply.

## Helper scripts

| Script                                                  | Description                                   |
| ------------------------------------------------------- | --------------------------------------------- |
| `../../../scripts/list-profiles.sh --platform AppleOsX` | List all macOS profiles in UEM with their IDs |
