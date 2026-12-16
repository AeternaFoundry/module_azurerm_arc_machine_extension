variable "arc_machine_extensions" {
  description = <<EOT
Map of arc_machine_extensions, attributes below
Required:
    - arc_machine_id
    - location
    - name
    - publisher
    - type
Optional:
    - automatic_upgrade_enabled
    - force_update_tag
    - protected_settings
    - protected_settings_key_vault_id (with protected_settings_key_vault_secret_name, reads protected_settings from Key Vault instead)
    - protected_settings_key_vault_secret_name (with protected_settings_key_vault_id, reads protected_settings from Key Vault instead)
    - settings
    - tags
    - type_handler_version
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    arc_machine_id                           = string
    location                                 = string
    name                                     = string
    publisher                                = string
    type                                     = string
    automatic_upgrade_enabled                = optional(bool)
    force_update_tag                         = optional(string)
    protected_settings                       = optional(string)
    protected_settings_key_vault_id          = optional(string)
    protected_settings_key_vault_secret_name = optional(string)
    settings                                 = optional(string)
    tags                                     = optional(map(string))
    type_handler_version                     = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        (v.protected_settings_key_vault_id == null) == (v.protected_settings_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both protected_settings_key_vault_id and protected_settings_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        (length(v.name) > 0) && (!strcontains(v.name, "/"))
      )
    ])
    error_message = "all of: must not be empty; must not contain any of: /"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        can(regex("^(/[^/]+/[^/]+)+$", v.arc_machine_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        v.force_update_tag == null || (length(v.force_update_tag) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        v.protected_settings == null || (can(jsondecode(v.protected_settings)))
      )
    ])
    error_message = "must be valid JSON"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        length(v.publisher) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        v.settings == null || (can(jsondecode(v.settings)))
      )
    ])
    error_message = "must be valid JSON"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        length(v.type) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        v.type_handler_version == null || (length(v.type_handler_version) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_machine_extensions : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

