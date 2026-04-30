variable "mac_apps" {
  type = map(object({
    org_group_id    = number
    dmg_file_path   = string
    plist_file_path = string
    app_version     = string

    assignment = object({
      excluded_smart_groups = list(string)
      assignments = list(object({
        priority = number
        distribution = object({
          name                = string
          description         = string
          smart_groups        = list(string)
          app_delivery_method = string
        })
        restriction = object({
          remove_on_unenroll = bool
        })
      }))
    })
  }))
}