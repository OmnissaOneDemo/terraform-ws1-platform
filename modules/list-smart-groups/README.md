# List Smart Groups

Discover available smart groups in your Workspace ONE UEM environment. Use this to find the `smart_group_id` needed when assigning profiles.

## Prerequisites

- Terraform installed
- UEM provider credentials configured via environment variables:
  - `UEM_INSTANCE_URL`
  - `UEM_TENANT_CODE`
  - `UEM_AUTH_METHOD` (`basic` or `oauth2`)
  - `UEM_USERNAME` / `UEM_PASSWORD` (for basic auth)
  - `UEM_CLIENT_ID` / `UEM_CLIENT_SECRET` / `UEM_OAUTH2_TOKEN_URL` (for oauth2)

## Usage

```bash
cd modules/list-smart-groups
```

(`terraform init` is not required while the `omnissa/uem` provider is loaded
via `dev_overrides` from the repo-root `dev.tfrc`.)

### List all smart groups in an org group

```bash
terraform apply -var 'org_group_id=14165'
```

### Filter by name

```bash
terraform apply -var 'org_group_id=14165' -var 'name_filter=macOS'
```

### Example output

```
smart_groups = [
  {
    name           = "All macOS Devices"
    smart_group_id = 12345
    uuid           = "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
  },
  {
    name           = "macOS — Corporate"
    smart_group_id = 78901
    uuid           = "f9e8d7c6-b5a4-3210-fedc-ba0987654321"
  },
]
```

## Using the result

Copy the `smart_group_id` into your profile module's `terraform.tfvars`:

### Assign the same smart group to all profiles (module-level default)


### Assign different smart groups per profile

```hcl
profiles = {
  strict = {
    assigned_smart_groups = ["12345"]
    name           = "Strict Passcode"
  }
  basic = {
    name           = "Basic Passcode"
    excluded_smart_groups = ["44100"]
  }
  unassigned = {
    name = "No Smart Group"
    # smart_group_id omitted — no assignment
  }
}
```
