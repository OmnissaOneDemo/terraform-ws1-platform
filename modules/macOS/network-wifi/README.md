# network-macOS-wifi

Manages one or more Workspace ONE UEM Wi-Fi network profiles for macOS devices.
Profiles are declared as a map so you can manage any number in a single module
call — some imported from UEM, some created fresh — without duplicating HCL.

## What it configures

- One or more Wi-Fi network payloads (SSID, security type, auto-join, hidden network)
- Optional EAP-TLS certificate-based authentication via the two-step credential flow:
  1. `credentials_list` uploads a client certificate (.pfx) to UEM
  2. `network_list` references that credential by name via `identity_certificate`

## Supported security types

- WEP
- WPA / WPA2 Personal (PSK)
- WPA2 Enterprise (EAP-TLS, PEAP, etc.)

## Prerequisites

- Workspace ONE UEM tenant with API access
- Organization group ID where profiles will be assigned
- Provider credentials set via environment variables (see `providers.tf`)
- UEM console access to look up profile IDs and current settings
- For EAP-TLS with an uploaded certificate: a client certificate in PKCS#12 (.pfx) format
- For EAP-TLS via a defined Certificate Authority: Use `../../../scripts/list-certificate-authorities.sh` to list certificate authorities.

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
    name      = "macOS Corporate Wi-Fi"
    import_id = "209562:AppleOsX"   # triggers import on first apply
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

Run this command to print a `profiles` block in HCL format, with only non-null,
non-empty Wi-Fi fields included:

```bash
{
  printf 'profiles = '
  terraform output -json profiles | jq '
    to_entries
    | map(.value |= ({ name, description, import_id, network_list, credentials_list }
                     | with_entries(select(.value != null and .value != "" and .value != []))))
    | from_entries
  '
} | terraform fmt -
```

The pipeline:

- emits each profile keyed by its map key
- keeps only `name`, `description`, `import_id`, `network_list`, `credentials_list`
- drops fields that are `null`, empty string, or empty list
- runs the result through `terraform fmt` so it pastes cleanly into `terraform.tfvars`

Copy the formatted output directly into `terraform.tfvars`. Omitted fields tell
the provider not to send anything for them, matching UEM's current state.

> Note: `credentials_list` certificate payloads and passwords are sensitive.
> The `profiles` output is marked `sensitive = true`; redact before sharing.

**Step 5 — Verify no changes are detected**

```bash
terraform plan
```

Expected output: `No changes. Your infrastructure matches the configuration.`

If a diff appears, the UEM profile has settings not reflected in your tfvars.
Adjust the values to match, or let Terraform enforce your desired state.

---

### 2. Add a new profile alongside the imported one

Create a brand-new Wi-Fi profile in UEM while continuing to manage the imported one.

**Step 1 — Add a second entry to `terraform.tfvars` (no `import_id`)**

```hcl
org_group_id = "117136"

profiles = {
  # Existing — already in state
  corporate = {
    name      = "macOS Corporate Wi-Fi"
    import_id = "209562:AppleOsX"
    network_list = [
      {
        service_set_identifier = "Corp-WPA2"
        security_type          = "WPA2"
        auto_join              = true
        # password supplied via TF_VAR_wifi_passwords — see section 5
      }
    ]
  }

  # New — Terraform will create this in UEM
  guest = {
    name = "macOS Guest Wi-Fi"
    network_list = [
      {
        service_set_identifier = "Guest"
        security_type          = "None"
        auto_join              = false
        hidden_network         = false
        network_interface      = "BuiltInWireless"
      }
    ]
  }
}
```

> For PSK / WPA-Personal SSIDs, leave `password` out of `terraform.tfvars` and
> supply it via `TF_VAR_wifi_passwords` instead — see [section 5](#5-keep-psks-out-of-terraformtfvars).

**EAP-TLS via a defined Certificate Authority** — Use the helper utlity to find the certificate authority and templates

Add a `credentials_list` entry referencing those IDs and join it from network_list[*].identity_certificate by `credential_name`:

```hcl
corporate_eaptls = {
  name = "macOS Corporate Wi-Fi (EAP-TLS)"
  network_list = [
    {
      service_set_identifier = "Corp-EAPTLS"
      security_type          = "WPA2Enterprise"
      auto_join              = true
      tls                    = true
      network_interface      = "BuiltInWireless"
      identity_certificate   = "corp-eaptls" # joins to credentials_list below
    }
  ]
  credentials_list = [
    {
      credential_source     = "DefinedCA"
      credential_name       = "corp-eaptls"
      certificate_authority = 1234  # CA ID from the table above
      certificate_template  = 12345 # Template ID from the table above
    }
  ]
}
```

**Step 2 — Preview and apply**

```bash
terraform plan    # shows: 1 to add, 0 to change, 0 to destroy
terraform apply
```

Terraform creates `uem_profile.macos_wifi["guest"]` in UEM and adds it to state.
The `corporate` profile is untouched.

**Step 3 — Confirm both are in state**

```bash
terraform output -json profiles | jq 'keys'
# ["corporate", "guest"]
```

---

### 3. Update one setting on one profile

Change a single Wi-Fi field on one profile without touching the other.

**Step 1 — Edit only that entry in `terraform.tfvars`**

For example, disable auto-join on `guest`:

```hcl
  guest = {
    name = "macOS Guest Wi-Fi"
    network_list = [
      {
        service_set_identifier = "Guest"
        security_type          = "None"
        auto_join              = false   # changed
      }
    ]
  }
```

Leave the `corporate` block exactly as-is.

**Step 2 — Preview the diff**

```bash
terraform plan
```

Expected output: `1 to change` — only `uem_profile.macos_wifi["guest"]` is updated.
The `corporate` profile shows no changes.

**Step 3 — Apply**

```bash
terraform apply
```

UEM receives the update for `guest` only.

---

### 4. Delete one profile, keep the other

Remove a single profile from UEM while leaving the remaining ones in place.

**Step 1 — Remove the entry from `terraform.tfvars`**

```hcl
profiles = {
  corporate = {
    name      = "macOS Corporate Wi-Fi"
    import_id = "209562:AppleOsX"
    # ...
  }
  # guest block removed
}
```

**Step 2 — Preview**

```bash
terraform plan
```

Expected output: `1 to destroy` — only `uem_profile.macos_wifi["guest"]`.
The `corporate` profile shows no changes.

**Step 3 — Apply**

```bash
terraform apply
```

`guest` is deleted from UEM. `corporate` is untouched.

**Alternative — remove from state only (keep in UEM)**

If you want Terraform to stop managing a profile without deleting it from UEM:

```bash
terraform state rm 'uem_profile.macos_wifi["guest"]'
```

Then remove the `guest` block from `terraform.tfvars`. The profile remains in
UEM unmanaged.

---

### 5. Keep PSKs out of `terraform.tfvars`

The `password` field on `network_list` is sensitive and `terraform.tfvars` is
the wrong place for it. Use the `wifi_passwords` variable to inject PSKs from
the environment instead — the value is merged into the first `network_list`
entry of the profile whose key matches.

**Step 1 — Omit `password` from `terraform.tfvars`**

```hcl
profiles = {
  corporate_psk = {
    name = "macOS Corporate Wi-Fi (PSK)"
    network_list = [
      {
        service_set_identifier = "Corp-WPA2"
        security_type          = "WPA2"
        auto_join              = true
        # password intentionally omitted — supplied via TF_VAR_wifi_passwords
      }
    ]
  }
}
```

**Step 2 — Export the PSK as JSON**

`TF_VAR_<name>` only sets top-level variables, so the password must be passed
as a JSON map keyed by profile key:

```bash
export TF_VAR_wifi_passwords='{"corporate_psk":"hunter2"}'
terraform apply
```

For multiple profiles:

```bash
export TF_VAR_wifi_passwords='{"corporate_psk":"hunter2","lab_psk":"correct horse"}'
```

Prefer a secret manager (`op run --`, `aws-vault exec`, `vault read`) or a
gitignored `.envrc` over plain `export` so the PSK never lands in shell
history. The state file will still contain the PSK — protect the backend
accordingly.

If a profile key has both an inline `password` in `terraform.tfvars` and an
entry in `wifi_passwords`, the env var wins.

---

### 6. EAP-TLS with a self-signed (Upload) certificate

Use this when you don't have a UEM-defined CA and just need to test EAP-TLS
end-to-end with a certificate you control. Same `credentials_list` join as
section 5, but `credential_source = "Upload"` and the `.pfx` is loaded from
disk via the `pfx_files` variable.

**Step 1 — Generate a self-signed PKCS#12**

```bash
cd modules/macOS/network-wifi
mkdir -p certs
openssl req -x509 -newkey rsa:2048 -keyout /tmp/k.key -out /tmp/c.crt \
  -days 365 -nodes -subj "/CN=lab-eaptls/O=LabTesting"
openssl pkcs12 -export -out certs/lab-eaptls.pfx \
  -inkey /tmp/k.key -in /tmp/c.crt \
  -password pass:changeit -name "lab-eaptls"
rm -f /tmp/k.key /tmp/c.crt
```

`certs/` and `*.pfx` are in `.gitignore` — the file stays local.

**Step 2 — Add the profile and `pfx_files` map to `terraform.tfvars`**

`.tfvars` files only accept literal values, so `filebase64()` can't be called
there. Put the **path** in `pfx_files`; `main.tf` calls `filebase64()` and
injects the result as `credentials_list[0].certificate_payload`:

```hcl
pfx_files = {
  lab_eaptls = "./certs/lab-eaptls.pfx"
}

profiles = {
  lab_eaptls = {
    name = "macOS Lab Wi-Fi (Self-signed EAP-TLS)"
    network_list = [
      {
        service_set_identifier = "Lab-EAPTLS"
        security_type          = "WPA2Enterprise"
        auto_join              = true
        tls                    = true
        identity_certificate   = "lab-eaptls" # joins to credentials_list below
      }
    ]
    credentials_list = [
      {
        credential_source                = "Upload"
        credential_name                  = "lab-eaptls"
        allow_access_to_all_applications = true
        key_is_extractable               = false
        # certificate_payload  injected from pfx_files["lab_eaptls"]
        # certificate_password injected from cert_passwords["lab_eaptls"]
      }
    ]
  }
}
```

**Step 3 — Apply, with secrets supplied via env vars**

`pfx_files` (the `.pfx` path) and `cert_passwords` (the file's password) are
both top-level `map(string)` variables, set via `TF_VAR_*` so the values
never land in `terraform.tfvars` or shell history. `cert_passwords` is
declared `sensitive = true` and uses the same `nonsensitive(keys(...))`
membership-test pattern as `wifi_passwords` — see section 5 for why that
matters.

```bash
export TF_VAR_pfx_files='{"lab_eaptls":"./certs/lab-eaptls.pfx"}'
export TF_VAR_cert_passwords='{"lab_eaptls":"changeit"}'
terraform apply
```

Multiple profiles — same JSON map shape for each variable, keyed by
profile key:

```bash
export TF_VAR_pfx_files='{"lab_eaptls":"./certs/lab-eaptls.pfx","field":"/abs/field.pfx"}'
export TF_VAR_cert_passwords='{"lab_eaptls":"changeit","field":"<field-pfx-pw>"}'
```

Notes that apply to both vars:

- `TF_VAR_<name>` only sets top-level variables, so the value must be the
  entire JSON map. Single-quote it so the shell doesn't strip inner double
  quotes.
- An env-var entry **replaces** the same key in `terraform.tfvars` —
  useful for keeping placeholder paths/credentials in tfvars (or omitting
  them entirely) while injecting real values on shared workstations or CI.
- For automated pipelines, prefer a secret manager wrapper
  (`op run --`, `aws-vault exec --`, `vault read -field=...`) over plain
  `export` so the values don't land in shell history.

Path-specific (`pfx_files`):

- Paths can be relative (resolved against the module's working directory
  at plan time) or absolute. The file must exist when `terraform plan`
  runs; `filebase64()` is evaluated then.

Terraform reads the `.pfx`, base64-encodes it, uploads it as the credential
payload along with `certificate_password`, and stores the UEM-assigned
`certificate_id` in state. The profile then references the credential by
`credential_name` from the network entry's `identity_certificate`.

---

## Variable reference


| Variable          | Type          | Required | Description                                                                                                                          |
| ----------------- | ------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `org_group_id`    | `string`      | Yes      | UEM organization group ID for all profiles in this call                                                                              |
| `profiles`        | `map(object)` | No       | Map of profiles to manage; empty map = nothing created                                                                               |
| `wifi_passwords`  | `map(string)` | No       | Profile-key → PSK overrides for `network_list[0].password`. Sensitive. Pass via `TF_VAR_wifi_passwords`.                             |
| `pfx_files`       | `map(string)` | No       | Profile-key → filesystem path to a `.pfx` file. Loaded via `filebase64()` and injected as `credentials_list[0].certificate_payload`. |
| `cert_passwords`  | `map(string)` | No       | Profile-key → PKCS#12 password overrides for `credentials_list[0].certificate_password`. Sensitive. Pass via `TF_VAR_cert_passwords`. |


### Profile object fields


| Field              | Type           | Default  | Description                                                               |
| ------------------ | -------------- | -------- | ------------------------------------------------------------------------- |
| `name`             | `string`       | required | Display name in UEM                                                       |
| `import_id`        | `string`       | `null`   | `"<profile_id>:AppleOsX"` — adopt existing profile; omit to create fresh  |
| `description`      | `string`       | `null`   | Optional profile description                                              |
| `network_list`     | `list(object)` | `[]`     | Wi-Fi network payloads — leave empty on imported profiles to avoid drift  |
| `credentials_list` | `list(object)` | `[]`     | Certificate payloads referenced by `network_list[*].identity_certificate` |


### `network_list` object fields

Grouped for readability. Only `service_set_identifier` and `security_type` are
required; everything else is optional and falls through to UEM defaults when
`null`.

#### Required


| Field                    | Type     | Description                                                                    |
| ------------------------ | -------- | ------------------------------------------------------------------------------ |
| `service_set_identifier` | `string` | SSID                                                                           |
| `security_type`          | `string` | `None`, `WEP`, `WPA`, `WPA2`, `WPA2Enterprise`, `WPA3`, `WPA3Enterprise`, etc. |


#### General


| Field                                   | Type     | Description                                           |
| --------------------------------------- | -------- | ----------------------------------------------------- |
| `network_interface`                     | `string` | Interface scope, e.g. `BuiltInWireless` or `Ethernet` |
| `hidden_network`                        | `bool`   | SSID is not broadcast                                 |
| `auto_join`                             | `bool`   | Automatically join when in range                      |
| `disable_association_mac_randomization` | `bool`   | Disable MAC address randomization for this SSID       |


#### PSK / WPA-Personal


| Field      | Type     | Description                                                                               |
| ---------- | -------- | ----------------------------------------------------------------------------------------- |
| `password` | `string` | Pre-shared key for WEP / WPA / WPA2 Personal. Sensitive — prefer `TF_VAR_wifi_passwords`. |


#### macOS-specific


| Field                               | Type   | Description                                                            |
| ----------------------------------- | ------ | ---------------------------------------------------------------------- |
| `use_as_login_window_configuration` | `bool` | Authenticate to the network at login window (macOS only)               |
| `use_directory_authentication`      | `bool` | Use the device's directory credentials for authentication (macOS only) |


#### EAP family toggles

For `security_type = "WPA2Enterprise"` (or any Enterprise variant). Set the
booleans for the EAP method(s) you want to enable; UEM honors the union.


| Field                 | Type     | Description                                     |
| --------------------- | -------- | ----------------------------------------------- |
| `tls`                 | `bool`   | Enable EAP-TLS                                  |
| `ttls`                | `bool`   | Enable TTLS                                     |
| `leap`                | `bool`   | Enable LEAP                                     |
| `peap`                | `bool`   | Enable PEAP                                     |
| `eap_fast`            | `bool`   | Enable EAP-FAST                                 |
| `eap_sim`             | `bool`   | Enable EAP-SIM                                  |
| `eap_aka`             | `bool`   | Enable EAP-AKA                                  |
| `tls_minimum_version` | `string` | Minimum TLS version (default `1.0`), e.g. `1.2` |
| `tls_maximum_version` | `string` | Maximum TLS version (default `1.2`)             |


#### EAP credentials


| Field                    | Type           | Description                                                                                    |
| ------------------------ | -------------- | ---------------------------------------------------------------------------------------------- |
| `user_name`              | `string`       | EAP username (literal or UEM lookup token like `{EmailUserName}`, `{EmailDomain}`)             |
| `user_password`          | `string`       | EAP password. Sensitive.                                                                       |
| `identity_certificate`   | `string`       | Joins to a `credential_name` in `credentials_list`. Required for EAP-TLS.                      |
| `inner_identity`         | `string`       | Inner authentication method for TTLS (e.g. `PAP`, `MSCHAPv2`)                                  |
| `outer_identity`         | `string`       | Anonymous outer identity for TTLS / PEAP / EAP-FAST (hides the real identity from the network) |
| `use_pac`                | `bool`         | EAP-FAST: use a Protected Access Credential                                                    |
| `allow_two_rands`        | `bool`         | EAP-SIM: allow two RANDs                                                                       |
| `trusted_certificates`   | `list(string)` | Names of certificates the device must trust for the RADIUS server                              |
| `allow_trust_exceptions` | `bool`         | Let the user override certificate trust prompts                                                |


#### Proxy


| Field               | Type     | Description                                                          |
| ------------------- | -------- | -------------------------------------------------------------------- |
| `proxy_type`        | `string` | `None`, `Manual`, `Auto`                                             |
| `proxy_server`      | `string` | Proxy hostname (`Manual`)                                            |
| `proxy_server_port` | `number` | Proxy port (`Manual`)                                                |
| `proxy_username`    | `string` | Proxy auth username                                                  |
| `proxy_password`    | `string` | Proxy auth password. Sensitive.                                      |
| `proxy_url`         | `string` | URL of the PAC file (`Auto`)                                         |
| `pac_fallback`      | `bool`   | If `false`, block direct connection when the PAC file is unreachable |


### `credentials_list` object fields


| Field                              | Type     | Description                                                                                                                                                    |
| ---------------------------------- | -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `credential_source`                | `string` | `Upload` (base64 cert) or `DefinedCertificateAuthority` (existing UEM CA). Some tenants use the alias `DefinedCA` interchangeably.                             |
| `credential_name`                  | `string` | Logical join key referenced by `network_list[*].identity_certificate`. Required when `credential_source = "Upload"`; optional for DefinedCertificateAuthority. |
| `certificate_payload`              | `string` | Base64-encoded `.pfx` / `.p12` / `.cer`. Use `filebase64("path/to/cert.pfx")`. Sensitive.                                                                      |
| `certificate_password`             | `string` | Password protecting the cert file. Sensitive.                                                                                                                  |
| `certificate_id`                   | `number` | UEM-assigned numeric ID after upload — leave unset; the provider populates it on Read.                                                                         |
| `certificate_authority`            | `number` | UEM CA ID. Required for `DefinedCertificateAuthority`. Discover with `../../../scripts/list-certificate-authorities.sh`.                                       |
| `certificate_template`             | `number` | UEM template ID within that CA. Required for `DefinedCertificateAuthority`. Same discovery script.                                                             |
| `allow_access_to_all_applications` | `bool`   | If true, all apps on the device can use the private key                                                                                                        |
| `key_is_extractable`               | `bool`   | Allow private-key export from the Keychain (macOS 10.15+)                                                                                                      |


`null` for any optional field means "leave UEM's default in place".
Empty `network_list` / `credentials_list` on an imported profile means "do not
manage these payloads" — UEM keeps whatever is already configured.

## Outputs


| Output     | Type          | Description                                          |
| ---------- | ------------- | ---------------------------------------------------- |
| `profiles` | `map(object)` | Details of all managed profiles keyed by profile key |


Each entry includes: `id`, `name`, `uuid`, `import_id`, `platform`,
`profile_context`, `org_group_id`, `assignment_type`, `profile_scope`,
`is_active`, `description`, and the live `network_list` / `credentials_list`
returned by UEM after apply. The output is marked `sensitive` because
credential payloads may include certificate material.

## Helper scripts


| Script                                                  | Description                                   |
| ------------------------------------------------------- | --------------------------------------------- |
| `../../../scripts/list-profiles.sh --platform AppleOsX` | List all macOS profiles in UEM with their IDs |
| `../../../scripts/list-certificate-authorities.sh --platform AppleOsX` | List all macOS cert authority and templates |

