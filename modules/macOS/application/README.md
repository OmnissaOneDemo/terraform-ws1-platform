# macOS-application

Manages one or more Workspace ONE UEM macOS internal applications and their assignment rules.
Applications are declared as a map so you can manage any number in one module call.

## What it configures

- **Application upload** via `uem_mac_application` using DMG + plist metadata
- **Assignment** via `uem_application_assignment` with per-app:
  - `excluded_smart_groups`
  - one or more `assignments` entries (`priority`, `distribution`, `restriction`)
- App delivery method and Smart Group targeting per assignment block

## Provider behavior references

This module maps directly to provider resources and behavior implemented in:

- `terraform-provider-uem/internal/application/mac/resource.go`
- `terraform-provider-uem/internal/application/mac/resource_crud.go`
- `terraform-provider-uem/internal/application/assignment/resource.go`
- `terraform-provider-uem/internal/application/assignment/resource_crud.go`

Important import behavior from provider code:

- `uem_application_assignment` supports import using `application_uuid`.
- `uem_mac_application` import is **not supported** (provider returns `Import Not Supported`).

## Prerequisites

- Workspace ONE UEM tenant with API access
- Organization group ID where apps will be uploaded/assigned
- Provider credentials set via environment variables (see `providers.tf`)
- A valid `.dmg` installer and matching `pkginfo` `.plist`
- Smart Group IDs (UUIDs) for assignment targeting

---

## Smart group IDs

Assignments require Smart Group IDs (UUID strings), for example:

```hcl
smart_groups = ["b012031c-c54e-485c-86e8-5126ed0d1480"]
```

Use your tenant tooling/process to list Smart Groups, then place those IDs in each app's assignment block.

---

## Workflow

### 1. Create application + assignment (Create)

Add an app entry in `terraform.tfvars`:

```hcl
mac_apps = {
  ws1_intelligent_hub = {
    org_group_id    = 117136
    dmg_file_path   = "./apps/Ws1IntelligentHub-24.01.dmg"
    plist_file_path = "./apps/Ws1IntelligentHub-24.01.plist"
    app_version     = "24.01"

    assignment = {
      excluded_smart_groups = []
      assignments = [
        {
          priority = 0
          distribution = {
            name                = "Ws1IntelligentHub Auto Install"
            description         = "Deploy Ws1IntelligentHub to managed macOS devices"
            smart_groups        = ["b012031c-c54e-485c-86e8-5126ed0d1480"]
            app_delivery_method = "AUTO"
          }
          restriction = {
            remove_on_unenroll = true
          }
        }
      ]
    }
  }
}
```

Apply:

```bash
terraform plan
terraform apply
```

Expected: `1 to add` for `uem_mac_application.apps["ws1_intelligent_hub"]` and `uem_application_assignment.assignments["ws1_intelligent_hub"]`.

---

### 2. Change assignment only (Update)

Edit only the assignment block, for example change Smart Group or delivery method:

```hcl
assignment = {
  excluded_smart_groups = []
  assignments = [
    {
      priority = 0
      distribution = {
        name                = "Ws1IntelligentHub Pilot"
        description         = "Pilot deployment"
        smart_groups        = ["983e263f-128a-4104-b04c-b4a21ca85233"]
        app_delivery_method = "ON_DEMAND"
      }
      restriction = {
        remove_on_unenroll = true
      }
    }
  ]
}
```

Run:

```bash
terraform plan
terraform apply
```

Expected: assignment resource changes; app upload resource remains unchanged.

---

### 3. Change app package/version (Replace mac app)

If you change `dmg_file_path`, `plist_file_path`, `org_group_id`, or `app_version`, the provider schema marks these as `RequiresReplace` on `uem_mac_application`.

Example:

```hcl
app_version     = "24.02"
  dmg_file_path   = "./apps/Ws1IntelligentHub-24.02.dmg"
  plist_file_path = "./apps/Ws1IntelligentHub-24.02.plist"
```

Run:

```bash
terraform plan
terraform apply
```

Expected: Terraform replaces `uem_mac_application.apps["ws1_intelligent_hub"]` and reconciles assignment to the new `application_uuid`.

---

### 4. Remove one app entry (Delete)

Delete one key from `mac_apps` in `terraform.tfvars`.

Run:

```bash
terraform plan
terraform apply
```

Expected: that app and its assignment are destroyed; remaining app keys are untouched.

---

### 5. Import existing assignment (Import supported)

`uem_application_assignment` import ID is the **application UUID**.

If your module key is `ws1_intelligent_hub`, run:

```bash
terraform import 'uem_application_assignment.assignments["ws1_intelligent_hub"]' 'eeb7ebc4-5a13-4ac5-b499-9e182456fd13'
```

Then run `terraform plan` and align `assignment` fields in `terraform.tfvars` until no diff remains.

---

### 6. Import existing mac app (Import not supported)

`uem_mac_application` import is not implemented in the provider.

Attempting this will fail:

```bash
terraform import 'uem_mac_application.apps["ws1_intelligent_hub"]' 'some-id'
```

Provider behavior (from `internal/application/mac/resource_crud.go`): import returns an `Import Not Supported` diagnostic because required fields such as `dmg_file_path` and `plist_file_path` cannot be reconstructed from API state.

Recommended approach:

1. Declare the app in `mac_apps` with your local DMG/plist inputs.
2. Run `terraform apply` to let Terraform create/manage it.
3. Use assignment import only when adopting assignment state by `application_uuid`.

---

## Outputs

- `mac_applications`
  - Per key: `uuid`, `version`, `org_group`
- `application_assignments`
  - Per key: `application_uuid`, first assignment `smart_groups`
