variable "video_indexer_accounts" {
  description = <<EOT
Map of video_indexer_accounts, attributes below
Required:
    - location
    - name
    - resource_group_name
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - storage (block):
        - storage_account_id (required)
        - user_assigned_identity_id (optional)
Optional:
    - public_network_access
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location              = string
    name                  = string
    resource_group_name   = string
    public_network_access = optional(string)
    tags                  = optional(map(string))
    identity = object({
      identity_ids = optional(set(string))
      type         = string
    })
    storage = object({
      storage_account_id        = string
      user_assigned_identity_id = optional(string)
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        can(regex("^[0-9a-zA-Z-_]{1,60}$", v.name))
      )
    ])
    error_message = "[from validate.ServicePlanName: must match ^[0-9a-zA-Z-_]{1,60}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        can(regex("^(/[^/]+/[^/]+)+$", v.storage.storage_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        v.storage.user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.storage.user_assigned_identity_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        v.public_network_access == null || (contains(["Disabled", "Enabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"Enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.video_indexer_accounts : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

