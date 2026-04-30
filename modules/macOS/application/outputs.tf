output "mac_applications" {
  description = "All created mac applications"
  value = {
    for k, app in uem_mac_application.apps :
    k => {
      uuid        = app.uuid
      version     = app.app_version
      org_group   = app.org_group_id
    }
  }
}

output "application_assignments" {
  description = "Assignments mapped to applications"
  value = {
    for k, assign in uem_application_assignment.assignments :
    k => {
      application_uuid = assign.application_uuid
      smart_groups     = assign.assignments[0].distribution.smart_groups
    }
  }
}