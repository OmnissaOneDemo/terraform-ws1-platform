variable "uem_instance_url" {
  description = "Workspace ONE UEM instance URL"
  type        = string
}

variable "uem_tenant_code" {
  description = "Workspace ONE UEM tenant API key"
  type        = string
  sensitive   = true
}

variable "uem_auth_method" {
  description = "Authentication method: basic or oauth2"
  type        = string
  default     = "basic"
}

variable "uem_username" {
  description = "Username for basic auth"
  type        = string
  default     = ""
}

variable "uem_password" {
  description = "Password for basic auth"
  type        = string
  default     = ""
  sensitive   = true
}

variable "uem_client_id" {
  description = "OAuth2 client ID"
  type        = string
  default     = ""
}

variable "uem_client_secret" {
  description = "OAuth2 client secret"
  type        = string
  default     = ""
  sensitive   = true
}

variable "uem_oauth2_token_url" {
  description = "OAuth2 token endpoint URL"
  type        = string
  default     = ""
}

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
