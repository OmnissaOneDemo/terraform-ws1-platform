terraform {
  required_providers {
    uem = {
      source = "registry.terraform.io/omnissa/uem"
    }
  }
}

provider "uem" {}

variable "org_group_id" {
  description = "Organization group ID in UEM"
  type        = string
}

variable "name_filter" {
  description = "Optional: filter smart groups by name (substring match)"
  type        = string
  default     = ""
}

data "uem_smart_groups" "all" {
  name                  = var.name_filter != "" ? var.name_filter : null
  organization_group_id = var.org_group_id
}

output "smart_groups" {
  description = "Available smart groups matching the filter criteria"
  value = [
    for sg in data.uem_smart_groups.all.smart_groups : {
      smart_group_id = sg.smart_group_id
      name           = sg.name
      uuid           = sg.smart_group_uuid
    }
  ]
}
