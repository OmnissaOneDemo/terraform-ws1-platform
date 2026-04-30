terraform {
  required_providers {
    uem = {
      source  = "registry.terraform.io/omnissa/uem"
      version = ">= 0.1.0"
    }
  }
}

# Default (non-aliased) provider — required by Terraform even when all modules
# use the aliased provider. Kept in the same file as required_providers so the
# source mapping is always resolved, even with dev_overrides (no terraform init).
provider "uem" {
  instance_url     = var.uem_instance_url
  tenant_code      = var.uem_tenant_code
  auth_method      = var.uem_auth_method
  username         = var.uem_username
  password         = var.uem_password
  client_id        = var.uem_client_id
  client_secret    = var.uem_client_secret
  oauth2_token_url = var.uem_oauth2_token_url
}

provider "uem" {
  alias            = "ws1"
  instance_url     = var.uem_instance_url
  tenant_code      = var.uem_tenant_code
  auth_method      = var.uem_auth_method
  username         = var.uem_username
  password         = var.uem_password
  client_id        = var.uem_client_id
  client_secret    = var.uem_client_secret
  oauth2_token_url = var.uem_oauth2_token_url
}
