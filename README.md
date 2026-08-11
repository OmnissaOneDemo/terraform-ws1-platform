# terraform-ws1-platform

Terraform configurations for managing Omnissa Workspace ONE UEM, powered by the
`[omnissa/uem](../terraform-provider-uem)` Terraform provider
(`terraform-provider-uem`). The provider is **not yet published to the
Terraform Registry** — for now it is built locally and loaded via a
`dev_overrides` block in `[dev.tfrc](./dev.tfrc)`.

## Getting Started

### PrerequisitesTesting

- Terraform >= 1.0
- Go (for building the provider)
- `make`, `git`, `jq`
- macOS, Linux, or Windows (Git Bash and chocolatey)

### 1. Clone the repos as siblings

`make setup` expects `terraform-provider-uem` to live next to this repo.

```bash
git clone <terraform-provider-uem-url> terraform-provider-uem
git clone <terraform-ws1-platform-url> terraform-ws1-platform
cd terraform-ws1-platform
```

### 2. Run `make setup`

```bash
make setup
```

This builds and installs the `omnissa/uem` provider into your local plugin
cache (`~/.terraform.d/plugins/...` on macOS/Linux, `%APPDATA%/terraform.d/...`
on Windows Git Bash) and creates/expands `[dev.tfrc](./dev.tfrc)` with an
absolute path. See the [Makefile](./Makefile) for individual targets.

### 3. Configure credentials with `TF_VAR_*` environment variables

Variable names are lowercase after the `TF_VAR_` prefix — the standard
Terraform input-variable convention.

```bash
export TF_VAR_uem_instance_url="https://your-instance.awmdm.com"
export TF_VAR_uem_tenant_code="your-tenant-code"
export TF_VAR_uem_org_group_id="12345"

# Basic auth
export TF_VAR_uem_auth_method="basic"
export TF_VAR_uem_username="admin@example.com"
export TF_VAR_uem_password="your-password"

# OAuth2 alternative
# export TF_VAR_uem_auth_method="oauth2"
# export TF_VAR_uem_client_id="..."
# export TF_VAR_uem_client_secret="..."
# export TF_VAR_uem_oauth2_token_url="..."
```

### 4. Point Terraform at the local provider build

```bash
export TF_CLI_CONFIG_FILE="$(pwd)/dev.tfrc"
```

Because the provider is loaded via `dev_overrides`, **terraform init is not
required** — the binary is read directly from the local plugin path on every
run. A "Provider development overrides are in effect" warning will appear on
every command and can be ignored.

## Modules

Modules live under `modules/macOS/`. Each module is its own root configuration
with its own `main.tf`, `variables.tf`, and `terraform.tfvars` — they are
**not** orchestrated from the repo root. `cd` into the module directory before
running Terraform.

```bash
cd modules/macOS/security-passcode
terraform plan
terraform apply
```

Per-module documentation:


| Module                   | README                                                                                                   |
| ------------------------ | -------------------------------------------------------------------------------------------------------- |
| macOS Passcode           | [modules/macOS/security-passcode/README.md](modules/macOS/security-passcode/README.md)                   |
| macOS Custom Settings    | [modules/macOS/management-custom-settings/README.md](modules/macOS/management-custom-settings/README.md) |
| macOS Security & Privacy | [modules/macOS/security-gatekeeper/README.md](modules/macOS/security-gatekeeper/README.md)               |
| macOS Network — Wi-Fi    | [modules/macOS/network-wifi/README.md](modules/macOS/network-wifi/README.md)                             |


## Utility Scripts

Helper scripts under **[scripts/](./scripts)** for discovering Workspace ONE
resources you'll need to reference in `terraform.tfvars`:

- **[scripts/list-profiles.sh](./scripts/list-profiles.sh)** — lists existing
profiles with their IDs and platforms. Useful when importing existing
profiles into Terraform state.
- **[scripts/list-certificate-authorities.sh](./scripts/list-certificate-authorities.sh)**
— lists available Certificate Authorities and their templates, scoped to the
configured org group. Use the `(authority_id, template_id)` pair when
configuring a `DefinedCertificateAuthority` credential in the `network-wifi`
module.
- **[scripts/list-application.sh](./scripts/list-application.sh)** — lists
applications in Workspace ONE UEM with IDs/UUIDs and metadata. Supports
`--platform`, `--app-type` (e.g. `INTERNAL`, `PUBLIC`), and `--page-size`.

All three scripts are thin wrappers that delegate to the equivalent script in
the sibling `terraform-provider-uem` repo, and they read `TF_VAR_uem_*`
variables either from the process environment or from a local `.env` file
(passed via `--env`). Run any of them with `--help` for usage.

In addition, a Terraform-based discovery module is provided for smart groups:

- **[modules/list-smart-groups](./modules/list-smart-groups/README.md)** —
  lists smart groups in your Workspace ONE UEM environment via the
  `omnissa_smart_groups` data source. Use it to find the `smart_group_id`
  values you'll plug into a profile's `assigned_smart_groups` /
  `excluded_smart_groups`. See the module
  [README](./modules/list-smart-groups/README.md) for usage.

